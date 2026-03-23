// Local feed state when using placeholder / offline mode (likes & saves stay in memory).
// =============================================================================

import 'package:flutter/foundation.dart';
import '../api/mock_api.dart';
import '../models/post.dart';

class OfflineFeedNotifier extends ChangeNotifier {
  List<Post> _posts = [];
  final Set<String> _likedIds = {};
  final Set<String> _savedIds = {};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<Post> get posts => List.unmodifiable(_posts);
  Set<String> get likedIds => Set.unmodifiable(_likedIds);
  Set<String> get savedIds => Set.unmodifiable(_savedIds);

  List<Post> get likedPostsList =>
      _posts.where((p) => _likedIds.contains(p.id)).toList();

  List<Post> get savedPosts =>
      _posts.where((p) => _savedIds.contains(p.id)).toList();

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _posts = await MockApi.getFeed();
    _loaded = true;
    notifyListeners();
  }

  Future<void> reload() async {
    _posts = [];
    _likedIds.clear();
    _savedIds.clear();
    _loaded = false;
    await ensureLoaded();
  }

  void reset() {
    _posts = [];
    _likedIds.clear();
    _savedIds.clear();
    _loaded = false;
    notifyListeners();
  }

  void toggleLike(Post post) {
    final i = _posts.indexWhere((p) => p.id == post.id);
    if (i < 0) return;
    final p = _posts[i];
    if (_likedIds.contains(post.id)) {
      _likedIds.remove(post.id);
      _posts[i] = Post(
        id: p.id,
        authorId: p.authorId,
        authorName: p.authorName,
        authorAvatar: p.authorAvatar,
        content: p.content,
        imageUrl: p.imageUrl,
        videoUrl: p.videoUrl,
        likes: p.likes - 1,
        comments: p.comments,
      );
    } else {
      _likedIds.add(post.id);
      _posts[i] = Post(
        id: p.id,
        authorId: p.authorId,
        authorName: p.authorName,
        authorAvatar: p.authorAvatar,
        content: p.content,
        imageUrl: p.imageUrl,
        videoUrl: p.videoUrl,
        likes: p.likes + 1,
        comments: p.comments,
      );
    }
    notifyListeners();
  }

  void toggleSave(String postId) {
    if (_savedIds.contains(postId)) {
      _savedIds.remove(postId);
    } else {
      _savedIds.add(postId);
    }
    notifyListeners();
  }
}
