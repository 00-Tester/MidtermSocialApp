// Messages - list of followed users (only); send post to them
// =============================================================================

import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/firestore_service.dart';
import 'chat_thread_screen.dart';

class MessagesScreen extends StatefulWidget {
  final String currentUserId;
  final String? initialPostId;

  const MessagesScreen({super.key, required this.currentUserId, this.initialPostId});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _store = FirestoreService();
  List<AppUser> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _store.getMessageContacts(widget.currentUserId);
    if (mounted) {
      setState(() {
        _users = list;
        _loading = false;
      });
    }
  }

  void _sendPostToUser(AppUser toUser) {
    final postId = widget.initialPostId;
    if (postId == null) return;
    _store.sendPostToUser(postId, widget.currentUserId, toUser.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sent to ${toUser.username}'), duration: const Duration(seconds: 2)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.initialPostId != null ? 'Send to' : 'Messages', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      widget.initialPostId != null
                          ? 'Follow someone to send them posts.'
                          : 'Follow or be followed to start messaging.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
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
                          radius: 28,
                          backgroundColor: Colors.grey.shade300,
                          child: u.avatarUrl != null
                              ? ClipOval(child: Image.network(u.avatarUrl!, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _letter(u)))
                              : _letter(u),
                        ),
                        title: Text(u.username, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: u.displayName.isNotEmpty ? Text(u.displayName, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)) : null,
                        trailing: widget.initialPostId != null ? const Icon(Icons.send_outlined) : const Icon(Icons.chevron_right),
                        onTap: () {
                          if (widget.initialPostId != null) {
                            _sendPostToUser(u);
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatThreadScreen(
                                currentUserId: widget.currentUserId,
                                otherUser: u,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }

  Widget _letter(AppUser u) {
    final letter = u.username.isNotEmpty ? u.username[0].toUpperCase() : '?';
    return Text(letter, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade600));
  }
}
