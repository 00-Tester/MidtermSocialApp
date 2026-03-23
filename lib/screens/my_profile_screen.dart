// My profile - logged-in user's profile; edit profile here
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_session.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/post.dart';
import 'edit_profile_screen.dart';
import 'follows_list_screen.dart';
import '../widgets/post_preview_sheet.dart';
import 'comments_screen.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final _auth = AuthService();
  final _store = FirestoreService();
  AppUser? _user;
  List<Post> _posts = [];
  int _followersCount = 0;
  int _followingCount = 0;
  bool _loading = true;
  String? _error;
  bool _didInitLoad = false;

  Future<void> _showAccountMenu() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.switch_account),
                title: const Text('Switch account'),
                onTap: () => Navigator.of(context).pop('switch'),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log out'),
                onTap: () => Navigator.of(context).pop('logout'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (choice == 'switch' || choice == 'logout') {
      await _auth.signOut();
      if (!mounted) return;
      await context.read<AppSession>().setOfflineMode(false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(choice == 'switch' ? 'Signed out. You can log in with another account.' : 'Logged out.'),
        ),
      );
    }
  }

  String? get _currentUserId => _auth.currentFirebaseUser?.uid;

  void _openFollowers() {
    final uid = _currentUserId;
    if (uid == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FollowsListScreen(
          userId: uid,
          showFollowers: true,
          title: 'Followers',
        ),
      ),
    ).then((_) => _load());
  }

  void _openFollowing() {
    final uid = _currentUserId;
    if (uid == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FollowsListScreen(
          userId: uid,
          showFollowers: false,
          title: 'Following',
        ),
      ),
    ).then((_) => _load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitLoad) return;
    _didInitLoad = true;
    _load();
  }

  Future<void> _load() async {
    final session = context.read<AppSession>();
    if (session.offlineMode) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = null;
          _user = null;
        });
      }
      return;
    }
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = null;
        });
      }
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await _auth.getCurrentUser();
      final posts = await _store.getPostsByUser(uid);
      final followingIds = await _store.getFollowingIds(uid);
      final followers = await _store.getFollowerCount(uid);
      if (!mounted) return;
      setState(() {
        _user = user;
        _posts = posts;
        _followingCount = followingIds.length;
        _followersCount = followers;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst(RegExp(r'^\[.*?\]\s*'), '');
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
          title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_outline, size: 64, color: Colors.grey.shade500),
                const SizedBox(height: 16),
                Text(
                  'You are browsing in offline mode',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sign in to see your profile, posts, and followers from Firebase.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.4, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () async {
                    await context.read<AppSession>().setOfflineMode(false);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  ),
                  child: const Text('Log in or sign up'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final u = _user;
    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.grey.shade600),
                const SizedBox(height: 16),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _load,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (u == null) {
      return const Scaffold(body: Center(child: Text('Not logged in')));
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(u.username, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: _showAccountMenu,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      final updated = await Navigator.of(context).push<AppUser>(
                        MaterialPageRoute(builder: (_) => EditProfileScreen(user: u)),
                      );
                      if (updated != null && mounted) {
                        setState(() => _user = updated);
                        _auth.updateProfile(updated);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                    child: const Text('Edit profile'),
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
                      if (uid == null) return;
                      await showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: Colors.transparent,
                        showDragHandle: false,
                        builder: (_) {
                          return PostPreviewSheet(
                            post: post,
                            onOpenProfile: null,
                            onOpenComments: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CommentsScreen(
                                    postId: post.id,
                                    currentUserId: uid,
                                  ),
                                ),
                              );
                            },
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
