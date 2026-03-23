// Search - find accounts by username
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_session.dart';
import '../models/app_user.dart';
import '../services/firestore_service.dart';
import 'user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _historyKey = 'search_history';
  final _store = FirestoreService();
  final _controller = TextEditingController();
  List<AppUser> _results = [];
  List<String> _history = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }
    await _saveHistory(query.trim());
    setState(() => _loading = true);
    final list = await _store.searchUsers(query);
    if (mounted) {
      setState(() {
        _results = list;
        _loading = false;
      });
    }
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_historyKey) ?? <String>[];
    if (!mounted) return;
    setState(() => _history = list);
  }

  Future<void> _saveHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final next = <String>[query, ..._history.where((q) => q.toLowerCase() != query.toLowerCase())];
    if (next.length > 12) {
      next.removeRange(12, next.length);
    }
    await prefs.setStringList(_historyKey, next);
    if (!mounted) return;
    setState(() => _history = next);
  }

  Future<void> _removeHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final next = _history.where((q) => q != query).toList();
    await prefs.setStringList(_historyKey, next);
    if (!mounted) return;
    setState(() => _history = next);
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    if (!mounted) return;
    setState(() => _history = []);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSession>();
    if (session.offlineMode) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Search', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              'Sign in to search accounts. Offline mode only shows the sample feed on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.4, color: Colors.grey.shade700),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: TextFormField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'Search accounts',
            hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onFieldSubmitted: _search,
          onChanged: (v) {
            if (v.trim().isEmpty) {
              setState(() => _results = []);
            }
          },
        ),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _controller.text.trim().isEmpty
              ? _buildHistory()
          : _results.isEmpty && _controller.text.trim().isNotEmpty
              ? Center(child: Text('No accounts found', style: TextStyle(color: Colors.grey.shade600)))
              : ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final u = _results[index];
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey.shade300,
                        child: u.avatarUrl != null
                            ? ClipOval(child: Image.network(u.avatarUrl!, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _avatarLetter(u)))
                            : _avatarLetter(u),
                      ),
                      title: Text(u.username, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: u.displayName.isNotEmpty ? Text(u.displayName, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)) : null,
                      onTap: () {
                        _saveHistory(u.username);
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => UserProfileScreen(userId: u.id)),
                        );
                      },
                    );
                  },
                ),
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) {
      return Center(
        child: Text(
          'No recent searches',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
          child: Row(
            children: [
              const Text('Recent searches', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              TextButton(onPressed: _clearHistory, child: const Text('Clear all')),
            ],
          ),
        ),
        ..._history.map((q) {
          return ListTile(
            leading: Icon(Icons.history, color: Colors.grey.shade600),
            title: Text(q),
            trailing: IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => _removeHistory(q),
            ),
            onTap: () {
              _controller.text = q;
              _search(q);
            },
          );
        }),
      ],
    );
  }

  Widget _avatarLetter(AppUser u) {
    final letter = u.username.isNotEmpty ? u.username[0].toUpperCase() : '?';
    return Text(letter, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade600));
  }
}
