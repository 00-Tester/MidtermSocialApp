// PROFILE DETAIL - When you tap an account, this shows their full profile
// (big profile pic, name, bio, how many posts/followers, and the grid of pics)
// =============================================================================

import 'package:flutter/material.dart';
import '../config/placeholders.dart';

class ProfileDetailScreen extends StatelessWidget {
  final ProfilePlaceholder profile;

  const ProfileDetailScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(profile.username),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big profile pic and the numbers (posts, followers, following)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Big circle with their profile pic
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.grey.shade300,
                    child: ClipOval(
                      child: Image.network(
                        profile.avatarUrl,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Text(profile.username[0].toUpperCase(), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  // The three numbers
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statColumn(profile.postsCount.toString(), 'posts'),
                        _statColumn(_formatCount(profile.followers), 'followers'),
                        _statColumn(_formatCount(profile.following), 'following'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Their full name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(profile.fullName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
            // Their bio (the little paragraph about them)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(profile.bio, style: const TextStyle(fontSize: 14, height: 1.3)),
            ),
            const SizedBox(height: 16),
            // Grid of 6 pictures (their "posts")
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
              itemCount: profile.gridUrls.length,
              itemBuilder: (context, index) {
                return _PlaceholderGridItem(
                  imageUrl: profile.gridUrls[index],
                  index: index + 1,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// One square in the grid - shows the image, or a grey box with "Post 1" etc if it fails to load
class _PlaceholderGridItem extends StatelessWidget {
  final String imageUrl;
  final int index;

  const _PlaceholderGridItem({required this.imageUrl, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _placeholderBox();
        },
        errorBuilder: (_, __, ___) => _placeholderBox(),
      ),
    );
  }

  Widget _placeholderBox() {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 36, color: Colors.grey.shade500),
            const SizedBox(height: 4),
            Text('Post $index', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}
