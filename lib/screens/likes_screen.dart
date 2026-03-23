// Likes - posts the current user liked
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../services/firestore_service.dart';
import '../services/offline_feed_notifier.dart';
import '../widgets/instagram_post_card.dart';
import 'user_profile_screen.dart';
import 'comments_screen.dart';
import 'messages_screen.dart';

class LikesScreen extends StatefulWidget {
  final String userId;
  /// When true, reads liked posts from [OfflineFeedNotifier] instead of Firestore.
  final bool useOfflineLikes;

  const LikesScreen({
    super.key,
    required this.userId,
    this.useOfflineLikes = false,
  });

  @override
  State<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends State<LikesScreen> {
  final _store = FirestoreService();
  List<Post> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (!widget.useOfflineLikes) {
      _load();
    } else {
      _loading = false;
    }
  }

  Future<void> _load() async {
    if (widget.userId.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    final list = await _store.getLikedPosts(widget.userId);
    if (mounted) {
      setState(() {
        _posts = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.useOfflineLikes) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Likes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          centerTitle: true,
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
          elevation: 0,
        ),
        body: Consumer<OfflineFeedNotifier>(
          builder: (context, off, _) {
            final posts = off.likedPostsList;
            if (posts.isEmpty) {
              return Center(child: Text('No liked posts', style: TextStyle(color: Colors.grey.shade600)));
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
                      isLiked: true,
                      onAuthorTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sign in to view profiles.')),
                        );
                      },
                      onLikeChanged: () => context.read<OfflineFeedNotifier>().toggleLike(post),
                      onSaveChanged: () => context.read<OfflineFeedNotifier>().toggleSave(post.id),
                      isSaved: off.savedIds.contains(post.id),
                      onSendTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sign in to send messages.')),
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
        title: const Text('Likes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        elevation: 0,
      ),
      body: widget.userId.isEmpty
          ? Center(child: Text('Not logged in', style: TextStyle(color: Colors.grey.shade600)))
          : _loading
              ? const Center(child: CircularProgressIndicator())
              : _posts.isEmpty
                  ? Center(child: Text('No liked posts', style: TextStyle(color: Colors.grey.shade600)))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: _posts.length,
                        itemBuilder: (context, index) {
                          final post = _posts[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InstagramPostCard(
                              post: post,
                              currentUserId: widget.userId,
                              isLiked: true,
                              onCommentTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CommentsScreen(
                                      postId: post.id,
                                      currentUserId: widget.userId,
                                    ),
                                  ),
                                );
                              },
                              onAuthorTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => UserProfileScreen(userId: post.authorId),
                                  ),
                                );
                              },
                              onLikeChanged: () async {
                                await _store.unlikePost(post.id, widget.userId);
                                _load();
                              },
                              onSaveChanged: () async {
                                await _store.savePost(post.id, widget.userId);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Saved')),
                                );
                              },
                              onSendTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MessagesScreen(
                                      currentUserId: widget.userId,
                                      initialPostId: post.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
