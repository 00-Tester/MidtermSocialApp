// FEED SCREEN - Stories at top, then posts from Firestore
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/mock_api.dart';
import '../app_session.dart';
import '../config/placeholders.dart';
import '../models/post.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/offline_feed_notifier.dart';
import '../widgets/instagram_post_card.dart';
import '../widgets/post_preview_sheet.dart';
import 'user_profile_screen.dart';
import 'likes_screen.dart';
import 'messages_screen.dart';
import 'comments_screen.dart';
import 'story_viewer_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _auth = AuthService();
  final _store = FirestoreService();
  List<Post> _posts = [];
  List<Map<String, dynamic>> _stories = [];
  Set<String> _likedIds = {};
  Set<String> _savedIds = {};
  bool _loading = true;
  String? _error;
  bool _didInitLoad = false;

  Future<void> _openPostPreview(Post post, {required bool canOpenProfile, required bool canOpenComments}) async {
    final uid = _auth.currentFirebaseUser?.uid;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (_) {
        return PostPreviewSheet(
          post: post,
          onOpenProfile: canOpenProfile
              ? () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => UserProfileScreen(userId: post.authorId),
                    ),
                  );
                }
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sign in to view profiles.')),
                  );
                },
          onOpenComments: canOpenComments && uid != null
              ? () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CommentsScreen(postId: post.id, currentUserId: uid),
                    ),
                  );
                }
              : null,
        );
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitLoad) return;
    _didInitLoad = true;
    final session = context.read<AppSession>();
    if (session.offlineMode) {
      context.read<OfflineFeedNotifier>().ensureLoaded();
    } else {
      _loadFeed();
    }
  }

  Future<void> _loadFeed() async {
    String? uid;
    try {
      uid = _auth.currentFirebaseUser?.uid;
    } catch (_) {
      uid = null;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (uid != null) {
        _posts = await _store.getFeed(uid);
        _stories = await _store.getStories();
        _likedIds = await _store.getLikedPostIds(uid);
        _savedIds = await _store.getSavedPostIds(uid);
      } else {
        _posts = await MockApi.getFeed();
        _stories = [];
        _likedIds = {};
        _savedIds = {};
      }
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
          _posts = [];
          _stories = [];
          _likedIds = {};
          _savedIds = {};
        });
        try {
          final posts = await MockApi.getFeed();
          if (mounted) {
            setState(() {
              _posts = posts;
              _loading = false;
              _error = null;
            });
          }
        } catch (_) {}
      }
    }
  }

  Future<void> _onLike(Post post) async {
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null) return;
    final liked = _likedIds.contains(post.id);
    if (liked) {
      await _store.unlikePost(post.id, uid);
      setState(() {
        _likedIds = _likedIds..remove(post.id);
        final i = _posts.indexWhere((p) => p.id == post.id);
        if (i >= 0) {
          final p = _posts[i];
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
        }
      });
    } else {
      await _store.likePost(post.id, uid);
      setState(() {
        _likedIds = _likedIds..add(post.id);
        final i = _posts.indexWhere((p) => p.id == post.id);
        if (i >= 0) {
          final p = _posts[i];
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
      });
    }
  }

  Future<void> _onSave(Post post) async {
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null) return;
    final saved = _savedIds.contains(post.id);
    if (saved) {
      await _store.unsavePost(post.id, uid);
      setState(() => _savedIds = _savedIds..remove(post.id));
    } else {
      await _store.savePost(post.id, uid);
      setState(() => _savedIds = _savedIds..add(post.id));
    }
  }

  void _onSend(Post post) {
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MessagesScreen(
          initialPostId: post.id,
          currentUserId: uid,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSession>();
    if (session.offlineMode) {
      return _buildOfflineScaffold(context);
    }
    return _buildOnlineScaffold(context);
  }

  Widget _buildOfflineScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          Placeholders.appName,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LikesScreen(userId: '', useOfflineLikes: true),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.send_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sign in to use messages.')),
              );
            },
          ),
        ],
      ),
      body: Consumer<OfflineFeedNotifier>(
        builder: (context, off, _) {
          if (!off.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildOfflineScrollView(context, off);
        },
      ),
    );
  }

  Widget _buildOfflineScrollView(BuildContext context, OfflineFeedNotifier off) {
    final storyItems = MockApi.getStories()
        .map((s) => <String, dynamic>{'username': s.username, 'imageUrl': s.imageUrl, 'items': <Map<String, dynamic>>[]})
        .toList();
    return RefreshIndicator(
      onRefresh: () => context.read<OfflineFeedNotifier>().reload(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _StoriesStripFirestore(
              stories: storyItems,
              onStoryTap: (index) {
                if (storyItems.isNotEmpty && index < storyItems.length) {
                  final s = storyItems[index];
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StoryViewerScreen(story: s),
                    ),
                  );
                }
              },
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final post = off.posts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InstagramPostCard(
                    post: post,
                    currentUserId: null,
                    onPostTap: () => _openPostPreview(
                      post,
                      canOpenProfile: false,
                      canOpenComments: false,
                    ),
                    onAuthorTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sign in to view profiles.')),
                      );
                    },
                    isLiked: off.likedIds.contains(post.id),
                    onLikeChanged: () => context.read<OfflineFeedNotifier>().toggleLike(post),
                    isSaved: off.savedIds.contains(post.id),
                    onSaveChanged: () => context.read<OfflineFeedNotifier>().toggleSave(post.id),
                    onSendTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sign in to send posts in messages.')),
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
              childCount: off.posts.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildOnlineScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          Placeholders.appName,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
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
          IconButton(
            icon: const Icon(Icons.send_outlined),
            onPressed: () {
              final uid = _auth.currentFirebaseUser?.uid;
              if (uid != null) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => MessagesScreen(currentUserId: uid)),
                );
              }
            },
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.grey.shade600),
              const SizedBox(height: 16),
              Text('Could not load feed. Showing placeholder data.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _loadFeed, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    final storyItems = _stories.isEmpty
        ? MockApi.getStories()
            .map((s) => <String, dynamic>{'username': s.username, 'imageUrl': s.imageUrl, 'items': <Map<String, dynamic>>[]})
            .toList()
        : _stories;
    return RefreshIndicator(
      onRefresh: _loadFeed,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _StoriesStripFirestore(
              stories: storyItems,
              onStoryTap: (index) {
                if (index < _stories.length) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StoryViewerScreen(story: _stories[index]),
                    ),
                  );
                } else if (storyItems.isNotEmpty && index < storyItems.length) {
                  final s = storyItems[index];
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StoryViewerScreen(story: s),
                    ),
                  );
                }
              },
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final post = _posts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InstagramPostCard(
                    post: post,
                    currentUserId: _auth.currentFirebaseUser?.uid,
                    onPostTap: () => _openPostPreview(
                      post,
                      canOpenProfile: true,
                      canOpenComments: true,
                    ),
                    onAuthorTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => UserProfileScreen(userId: post.authorId),
                        ),
                      );
                    },
                    isLiked: _likedIds.contains(post.id),
                    onLikeChanged: () => _onLike(post),
                    isSaved: _savedIds.contains(post.id),
                    onSaveChanged: () => _onSave(post),
                    onSendTap: () => _onSend(post),
                    onCommentTap: () {
                      final uid = _auth.currentFirebaseUser?.uid;
                      if (uid == null) return;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CommentsScreen(postId: post.id, currentUserId: uid),
                        ),
                      );
                    },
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
                );
              },
              childCount: _posts.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _StoriesStripFirestore extends StatelessWidget {
  final List<Map<String, dynamic>> stories;
  final ValueChanged<int> onStoryTap;

  const _StoriesStripFirestore({required this.stories, required this.onStoryTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 115,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        itemCount: stories.length,
        itemBuilder: (context, index) {
          final s = stories[index];
          final username = s['username'] as String? ?? '';
          final imageUrl = s['imageUrl'] as String?;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: GestureDetector(
              onTap: () => onStoryTap(index),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade400, width: 2),
                      gradient: imageUrl != null
                          ? null
                          : LinearGradient(
                              colors: [Colors.orange.shade400, Colors.pink.shade400],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: imageUrl != null
                        ? ClipOval(
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              width: 64,
                              height: 64,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  username.isNotEmpty ? username[0].toUpperCase() : '?',
                                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 24),
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              username.isNotEmpty ? username[0].toUpperCase() : '?',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
                            ),
                          ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 72,
                    child: Text(
                      username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
