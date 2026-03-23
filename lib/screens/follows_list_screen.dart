import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/firestore_service.dart';
import 'user_profile_screen.dart';

class FollowsListScreen extends StatefulWidget {
  final String userId;
  final bool showFollowers;
  final String title;

  const FollowsListScreen({
    super.key,
    required this.userId,
    required this.showFollowers,
    required this.title,
  });

  @override
  State<FollowsListScreen> createState() => _FollowsListScreenState();
}

class _FollowsListScreenState extends State<FollowsListScreen> {
  final _store = FirestoreService();
  bool _loading = true;
  List<AppUser> _users = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ids = widget.showFollowers
          ? await _store.getFollowerIds(widget.userId)
          : await _store.getFollowingIds(widget.userId);
      final users = await _store.getUsersByIds(ids);
      if (!mounted) return;
      setState(() {
        _users = users;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700)),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : _users.isEmpty
                  ? Center(
                      child: Text(
                        widget.showFollowers ? 'No followers yet' : 'Not following anyone yet',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          final u = _users[index];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.grey.shade300,
                              child: u.avatarUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        u.avatarUrl!,
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            Icon(Icons.person, color: Colors.grey.shade700),
                                      ),
                                    )
                                  : Icon(Icons.person, color: Colors.grey.shade700),
                            ),
                            title: Text(u.username, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: u.displayName.isNotEmpty ? Text(u.displayName) : null,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => UserProfileScreen(userId: u.id)),
                              );
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}
