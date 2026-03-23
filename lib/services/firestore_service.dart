// Firestore service - posts, stories, follows, likes, saved, messages
// =============================================================================
// Uses lazy getters so the app does not crash when Firebase is not configured (e.g. web).

import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../config/app_config.dart';
import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/post.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._();
  factory FirestoreService() => _instance;

  FirestoreService._();

  FirebaseFirestore get _firestore {
    if (!firebaseReady) throw StateError('Firebase not ready');
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw StateError('Firebase not ready: $e');
    }
  }

  FirebaseStorage get _storage {
    if (!firebaseReady) throw StateError('Firebase not ready');
    try {
      return FirebaseStorage.instance;
    } catch (e) {
      throw StateError('Firebase not ready: $e');
    }
  }

  FirebaseAuth? get _auth {
    if (!firebaseReady) return null;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  /// Handles int or string (e.g. manual Firestore edits) without throwing.
  static int likesCountFromData(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.round();
    if (v is String) return int.tryParse(v.trim()) ?? 0;
    return 0;
  }

  String? get currentUserId => _auth?.currentUser?.uid;

  static int commentsCountFromData(dynamic v) => likesCountFromData(v);

  // ---------- Users ----------
  Future<AppUser?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return AppUser.fromMap(uid, doc.data());
  }

  Stream<AppUser?> userStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      return AppUser.fromMap(uid, doc.data());
    });
  }

  Future<List<AppUser>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];
    final qq = query.trim().toLowerCase();
    final q = await _firestore
        .collection('users')
        .where('usernameLower', isGreaterThanOrEqualTo: qq)
        .where('usernameLower', isLessThan: '${qq}z')
        .limit(20)
        .get();
    final list = <AppUser>[];
    for (final doc in q.docs) {
      final u = AppUser.fromMap(doc.id, doc.data());
      if (u != null) list.add(u);
    }
    return list;
  }

  // ---------- Follows ----------
  Future<void> follow(String followerId, String followingId) async {
    if (followerId == followingId) return;
    await _firestore
        .collection('follows')
        .doc('${followerId}_$followingId')
        .set({'followerId': followerId, 'followingId': followingId, 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> unfollow(String followerId, String followingId) async {
    await _firestore.collection('follows').doc('${followerId}_$followingId').delete();
  }

  Future<bool> isFollowing(String followerId, String followingId) async {
    final doc = await _firestore.collection('follows').doc('${followerId}_$followingId').get();
    return doc.exists;
  }

  Future<List<String>> getFollowingIds(String userId) async {
    final q = await _firestore.collection('follows').where('followerId', isEqualTo: userId).get();
    return q.docs.map((d) => d.data()['followingId'] as String).toList();
  }

  Future<List<String>> getFollowerIds(String userId) async {
    final q = await _firestore.collection('follows').where('followingId', isEqualTo: userId).get();
    return q.docs.map((d) => d.data()['followerId'] as String).toList();
  }

  Future<List<AppUser>> getUsersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final users = <AppUser>[];
    for (final id in ids) {
      final u = await getUser(id);
      if (u != null) users.add(u);
    }
    return users;
  }

  Future<int> getFollowerCount(String userId) async {
    final q = await _firestore.collection('follows').where('followingId', isEqualTo: userId).get();
    return q.docs.length;
  }

  // ---------- Posts ----------
  Future<String> uploadFile(File file, String path) async {
    final ref = _storage.ref().child(path);
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadBytes(Uint8List bytes, String path, {String? contentType}) async {
    final ref = _storage.ref().child(path);
    await ref.putData(
      bytes,
      contentType != null ? SettableMetadata(contentType: contentType) : null,
    );
    return await ref.getDownloadURL();
  }

  Future<void> addPost({
    required String authorId,
    required String caption,
    String? imageUrl,
    String? videoUrl,
  }) async {
    await _firestore.collection('posts').add({
      'authorId': authorId,
      'caption': caption,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'likesCount': 0,
      'commentsCount': 0,
    });
  }

  Future<void> addStory({required String authorId, required String mediaUrl, required bool isVideo}) async {
    await _firestore.collection('stories').add({
      'authorId': authorId,
      'mediaUrl': mediaUrl,
      'isVideo': isVideo,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<String>> _visibleAuthorIds(String userId) async {
    final followingIds = await getFollowingIds(userId);
    final ids = <String>{userId, ...followingIds};
    return ids.toList();
  }

  Stream<List<Post>> getFeedStream(String userId) {
    // Firestore does not allow real-time streams when the feed needs >10 authors
    // (because `whereIn` is limited). In that case we fallback to a one-shot fetch.
    return Stream.fromFuture(getFeed(userId));
  }

  Future<List<Post>> getFeed(String currentUserId) async {
    final visibleAuthorIds = await _visibleAuthorIds(currentUserId);
    if (visibleAuthorIds.isEmpty) return [];

    final authorCache = <String, AppUser?>{};
    Future<AppUser?> getCachedUser(String uid) async {
      if (authorCache.containsKey(uid)) return authorCache[uid];
      final u = await getUser(uid);
      authorCache[uid] = u;
      return u;
    }

    final postsWithCreatedAt = <({Post post, DateTime createdAt})>[];

    int chunkSize = 10;
    for (var i = 0; i < visibleAuthorIds.length; i += chunkSize) {
      final chunk = visibleAuthorIds.sublist(i, (i + chunkSize).clamp(0, visibleAuthorIds.length));

      Query query;
      if (chunk.length == 1) {
        query = _firestore
            .collection('posts')
            .where('authorId', isEqualTo: chunk.first)
            .orderBy('createdAt', descending: true)
            .limit(100);
      } else {
        query = _firestore
            .collection('posts')
            .where('authorId', whereIn: chunk)
            .orderBy('createdAt', descending: true)
            .limit(100);
      }

      final snap = await query.get();
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data == null) continue;
        final authorId = data['authorId'] as String? ?? '';
        final author = await getCachedUser(authorId);

        final createdAtValue = data['createdAt'];
        final createdAt = createdAtValue is Timestamp ? createdAtValue.toDate() : DateTime.fromMillisecondsSinceEpoch(0);

        postsWithCreatedAt.add((
          post: Post(
            id: doc.id,
            authorId: authorId,
            authorName: author?.username ?? 'unknown',
            authorAvatar: author?.avatarUrl,
            content: data['caption'] as String? ?? '',
            imageUrl: data['imageUrl'] as String?,
            videoUrl: data['videoUrl'] as String?,
            likes: likesCountFromData(data['likesCount']),
            comments: commentsCountFromData(data['commentsCount']),
          ),
          createdAt: createdAt,
        ));
      }
    }

    postsWithCreatedAt.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return postsWithCreatedAt.map((e) => e.post).take(100).toList();
  }

  Future<List<Post>> getPostsByUser(String userId) async {
    final snap = await _firestore
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    final author = await getUser(userId);
    return snap.docs.map((doc) {
      final data = doc.data();
      return Post(
        id: doc.id,
        authorId: userId,
        authorName: author?.username ?? 'unknown',
        authorAvatar: author?.avatarUrl,
        content: data['caption'] as String? ?? '',
        imageUrl: data['imageUrl'] as String?,
        videoUrl: data['videoUrl'] as String?,
        likes: likesCountFromData(data['likesCount']),
        comments: commentsCountFromData(data['commentsCount']),
      );
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getStories() async {
    final now = DateTime.now();
    final dayAgo = now.subtract(const Duration(hours: 24));
    final snap = await _firestore
        .collection('stories')
        .where('createdAt', isGreaterThan: Timestamp.fromDate(dayAgo))
        .orderBy('createdAt', descending: true)
        .get();
    final byAuthor = <String, List<Map<String, dynamic>>>{};
    for (final doc in snap.docs) {
      final data = doc.data();
      final authorId = data['authorId'] as String? ?? '';
      byAuthor.putIfAbsent(authorId, () => []).add(data);
    }
    final result = <Map<String, dynamic>>[];
    for (final entry in byAuthor.entries) {
      final author = await getUser(entry.key);
      result.add({
        'authorId': entry.key,
        'username': author?.username ?? 'unknown',
        'imageUrl': author?.avatarUrl,
        'items': entry.value,
      });
    }
    return result;
  }

  // ---------- Likes ----------
  Future<void> likePost(String postId, String userId) async {
    await _firestore.collection('likes').doc('${postId}_$userId').set({'postId': postId, 'userId': userId});
    await _firestore.collection('posts').doc(postId).update({'likesCount': FieldValue.increment(1)});
  }

  Future<void> unlikePost(String postId, String userId) async {
    await _firestore.collection('likes').doc('${postId}_$userId').delete();
    await _firestore.collection('posts').doc(postId).update({'likesCount': FieldValue.increment(-1)});
  }

  Future<bool> isLiked(String postId, String userId) async {
    final doc = await _firestore.collection('likes').doc('${postId}_$userId').get();
    return doc.exists;
  }

  Future<Set<String>> getLikedPostIds(String userId) async {
    final q = await _firestore.collection('likes').where('userId', isEqualTo: userId).get();
    return q.docs.map((d) => d.data()['postId'] as String).toSet();
  }

  Future<Set<String>> getSavedPostIds(String userId) async {
    final q = await _firestore.collection('saved').where('userId', isEqualTo: userId).get();
    return q.docs.map((d) => d.data()['postId'] as String).toSet();
  }

  Future<List<Post>> getLikedPosts(String userId) async {
    final q = await _firestore.collection('likes').where('userId', isEqualTo: userId).get();
    final postIds = q.docs.map((d) => d.data()['postId'] as String).toList();
    if (postIds.isEmpty) return [];
    final posts = <Post>[];
    for (final id in postIds) {
      final doc = await _firestore.collection('posts').doc(id).get();
      if (!doc.exists) continue;
      final data = doc.data()!;
      final author = await getUser(data['authorId'] as String? ?? '');
      posts.add(Post(
        id: doc.id,
        authorId: data['authorId'] as String? ?? '',
        authorName: author?.username ?? 'unknown',
        authorAvatar: author?.avatarUrl,
        content: data['caption'] as String? ?? '',
        imageUrl: data['imageUrl'] as String?,
        videoUrl: data['videoUrl'] as String?,
        likes: likesCountFromData(data['likesCount']),
        comments: commentsCountFromData(data['commentsCount']),
      ));
    }
    return posts;
  }

  // ---------- Saved ----------
  Future<void> savePost(String postId, String userId) async {
    await _firestore.collection('saved').doc('${userId}_$postId').set({'userId': userId, 'postId': postId});
  }

  Future<void> unsavePost(String postId, String userId) async {
    await _firestore.collection('saved').doc('${userId}_$postId').delete();
  }

  Future<bool> isSaved(String postId, String userId) async {
    final doc = await _firestore.collection('saved').doc('${userId}_$postId').get();
    return doc.exists;
  }

  Future<List<Post>> getSavedPosts(String userId) async {
    final q = await _firestore.collection('saved').where('userId', isEqualTo: userId).get();
    final postIds = q.docs.map((d) => d.data()['postId'] as String).toList();
    if (postIds.isEmpty) return [];
    final posts = <Post>[];
    for (final id in postIds) {
      final doc = await _firestore.collection('posts').doc(id).get();
      if (!doc.exists) continue;
      final data = doc.data()!;
      final author = await getUser(data['authorId'] as String? ?? '');
      posts.add(Post(
        id: doc.id,
        authorId: data['authorId'] as String? ?? '',
        authorName: author?.username ?? 'unknown',
        authorAvatar: author?.avatarUrl,
        content: data['caption'] as String? ?? '',
        imageUrl: data['imageUrl'] as String?,
        videoUrl: data['videoUrl'] as String?,
        likes: likesCountFromData(data['likesCount']),
        comments: commentsCountFromData(data['commentsCount']),
      ));
    }
    return posts;
  }

  // ---------- Comments ----------
  Stream<List<Comment>> commentsStream(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((d) => Comment.fromMap(d.id, d.data()))
          .toList();
    });
  }

  Future<void> addComment({
    required String postId,
    required String authorId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final author = await getUser(authorId);
    await _firestore.collection('posts').doc(postId).collection('comments').add({
      'authorId': authorId,
      'authorName': author?.username ?? 'unknown',
      'authorAvatar': author?.avatarUrl,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('posts').doc(postId).update({'commentsCount': FieldValue.increment(1)});
  }

  // ---------- Messages (chats with followed users only) ----------
  Future<List<AppUser>> getFollowedUsersForMessages(String userId) async {
    final followingIds = await getFollowingIds(userId);
    if (followingIds.isEmpty) return [];
    final users = <AppUser>[];
    for (final id in followingIds) {
      final u = await getUser(id);
      if (u != null) users.add(u);
    }
    return users;
  }

  String _chatIdFor(String userA, String userB) {
    final pair = [userA, userB]..sort();
    return '${pair[0]}_${pair[1]}';
  }

  Future<List<AppUser>> getMessageContacts(String userId) async {
    final following = await getFollowingIds(userId);
    final followers = await getFollowerIds(userId);
    final ids = <String>{...following, ...followers};
    ids.remove(userId);
    return getUsersByIds(ids.toList());
  }

  Stream<List<Map<String, dynamic>>> messageStream(String currentUserId, String otherUserId) {
    final chatId = _chatIdFor(currentUserId, otherUserId);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
          .toList();
    });
  }

  Future<void> sendTextMessage(String text, String fromUserId, String toUserId) async {
    final chatId = _chatIdFor(fromUserId, toUserId);
    await _firestore.collection('chats').doc(chatId).collection('messages').add({
      'type': 'text',
      'text': text,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendPostToUser(String postId, String fromUserId, String toUserId) async {
    final chatId = _chatIdFor(fromUserId, toUserId);
    await _firestore.collection('chats').doc(chatId).collection('messages').add({
      'type': 'post',
      'postId': postId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
