// Saved posts - posts the current user saved
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_session.dart';
import '../models/post.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/offline_feed_notifier.dart';
import '../widgets/instagram_post_card.dart';
import 'likes_screen.dart';
import 'user_profile_screen.dart';
import 'comments_screen.dart';
import 'messages_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final _auth = AuthService();
  final _store = FirestoreService();
  List<Post> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final session = context.read<AppSession>();
    if (session.offlineMode) {
      await context.read<OfflineFeedNotifier>().ensureLoaded();
      if (mounted) setState(() => _loading = false);
      return;
    }
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    final list = await _store.getSavedPosts(uid);
    if (mounted) {
      setState(() {
        _posts = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSession>();
    if (session.offlineMode) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Saved', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Consumer<OfflineFeedNotifier>(
          builder: (context, off, _) {
            if (!off.isLoaded) {
              return const Center(child: CircularProgressIndicator());
            }
            final posts = off.savedPosts;
            if (posts.isEmpty) {
              return Center(child: Text('No saved posts', style: TextStyle(color: Colors.grey.shade600)));
            }
            return RefreshIndicator(
              onRefresh: () async {},
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InstagramPostCard(
                      post: post,
                      currentUserId: null,
                      isSaved: true,
                      onAuthorTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sign in to view profiles.')),
                        );
                      },
                      onLikeChanged: () => context.read<OfflineFeedNotifier>().toggleLike(post),
                      onSaveChanged: () => context.read<OfflineFeedNotifier>().toggleSave(post.id),
                      isLiked: off.likedIds.contains(post.id),
                      onSendTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sign in to send messages.')),
                        );
                      },
                      onLikeCountTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LikesScreen(userId: '', useOfflineLikes: true),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Saved', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _posts.isEmpty
              ? Center(child: Text('No saved posts', style: TextStyle(color: Colors.grey.shade600)))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _posts.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InstagramPostCard(
                        post: _posts[index],
                        currentUserId: _auth.currentFirebaseUser?.uid,
                        isSaved: true,
                        onCommentTap: () {
                          final uid = _auth.currentFirebaseUser?.uid;
                          if (uid == null) return;
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CommentsScreen(postId: _posts[index].id, currentUserId: uid),
                            ),
                          );
                        },
                        onAuthorTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => UserProfileScreen(userId: _posts[index].authorId),
                            ),
                          );
                        },
                        onLikeChanged: () async {
                          final uid = _auth.currentFirebaseUser?.uid;
                          if (uid == null) return;
                          await _store.likePost(_posts[index].id, uid);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Liked')),
                          );
                        },
                        onSendTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MessagesScreen(
                                currentUserId: _auth.currentFirebaseUser?.uid ?? '',
                                initialPostId: _posts[index].id,
                              ),
                            ),
                          );
                        },
                        onSaveChanged: () => _load(),
                        onLikeCountTap: () {
                          final uid = _auth.currentFirebaseUser?.uid;
                          if (uid != null) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LikesScreen(userId: uid),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                ),
    );
  }
}
