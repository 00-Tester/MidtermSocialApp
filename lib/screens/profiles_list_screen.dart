// PROFILES LIST - The Profile tab. Shows a list of all the accounts.
// Tap one to see their full profile.
// =============================================================================

import 'package:flutter/material.dart';
import '../config/placeholders.dart';
import 'profile_detail_screen.dart';

class ProfilesListScreen extends StatelessWidget {
  const ProfilesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Accounts'),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: Placeholders.profiles.length,
        itemBuilder: (context, index) {
          final p = Placeholders.profiles[index];
          return ListTile(
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey.shade300,
              child: ClipOval(
                child: Image.network(
                  p.avatarUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Text(p.username[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            title: Text(p.username, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(p.fullName, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfileDetailScreen(profile: p)),
              );
            },
          );
        },
      ),
    );
  }
}
