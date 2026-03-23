// User profile - another user's profile; follow / unfollow
// =============================================================================

import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/post.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'follows_list_screen.dart';
import '../widgets/post_preview_sheet.dart';
import 'comments_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _auth = AuthService();
  final _store = FirestoreService();
  AppUser? _user;
  List<Post> _posts = [];
  int _followersCount = 0;
  int _followingCount = 0;
  bool _isFollowing = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null) return;
    setState(() => _loading = true);
    final user = await _store.getUser(widget.userId);
    final posts = await _store.getPostsByUser(widget.userId);
    final followers = await _store.getFollowerCount(widget.userId);
    final followingIds = await _store.getFollowingIds(widget.userId);
    final isFollowing = await _store.isFollowing(uid, widget.userId);
    if (mounted) {
      setState(() {
        _user = user;
        _posts = posts;
        _followersCount = followers;
        _followingCount = followingIds.length;
        _isFollowing = isFollowing;
        _loading = false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null || _user == null) return;
    if (_isFollowing) {
      await _store.unfollow(uid, widget.userId);
      setState(() {
        _isFollowing = false;
        _followersCount = (_followersCount - 1).clamp(0, 999999);
      });
    } else {
      await _store.follow(uid, widget.userId);
      setState(() {
        _isFollowing = true;
        _followersCount++;
      });
    }
  }

  void _openFollowers() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FollowsListScreen(
          userId: widget.userId,
          showFollowers: true,
          title: 'Followers',
        ),
      ),
    ).then((_) => _load());
  }

  void _openFollowing() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FollowsListScreen(
          userId: widget.userId,
          showFollowers: false,
          title: 'Following',
        ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final u = _user;
    if (u == null) {
      return Scaffold(
        appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop())),
        body: const Center(child: Text('User not found')),
      );
    }
    final isMe = _auth.currentFirebaseUser?.uid == widget.userId;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(u.username, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: Colors.grey.shade300,
                      child: ClipOval(
                        child: u.avatarUrl != null
                            ? Image.network(u.avatarUrl!, width: 88, height: 88, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _avatarIcon())
                            : _avatarIcon(),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _statColumn(_posts.length.toString(), 'posts'),
                          _statColumn(_formatCount(_followersCount), 'followers', onTap: _openFollowers),
                          _statColumn(_formatCount(_followingCount), 'following', onTap: _openFollowing),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    if (u.bio.isNotEmpty) const SizedBox(height: 4),
                    if (u.bio.isNotEmpty) Text(u.bio, style: const TextStyle(fontSize: 14, height: 1.3)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (!isMe)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _toggleFollow,
                      style: FilledButton.styleFrom(
                        backgroundColor: _isFollowing ? Colors.grey.shade300 : Colors.black87,
                        foregroundColor: _isFollowing ? Colors.black87 : Colors.white,
                      ),
                      child: Text(_isFollowing ? 'Following' : 'Follow'),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                  childAspectRatio: 1,
                ),
                itemCount: _posts.length,
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  final uid = _auth.currentFirebaseUser?.uid;
                  return InkWell(
                    onTap: () async {
                      await showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: Colors.transparent,
                        showDragHandle: false,
                        builder: (_) {
                          return PostPreviewSheet(
                            post: post,
                            onOpenProfile: null,
                            onOpenComments: uid != null
                                ? () {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => CommentsScreen(
                                          postId: post.id,
                                          currentUserId: uid,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                          );
                        },
                      );
                    },
                    child: Container(
                      color: Colors.grey.shade200,
                      child: post.imageUrl != null
                          ? Image.network(post.imageUrl!, fit: BoxFit.cover)
                          : post.videoUrl != null
                              ? Center(child: Icon(Icons.videocam, color: Colors.grey.shade600))
                              : null,
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatarIcon() {
    return Icon(Icons.person, size: 48, color: Colors.grey.shade600);
  }

  Widget _statColumn(String value, String label, {VoidCallback? onTap}) {
    final child = Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: child,
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
