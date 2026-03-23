// STORIES STRIP - The row of circles at the top (swipe left to see more)
// =============================================================================

import 'package:flutter/material.dart';
import '../config/placeholders.dart';

class StoriesStrip extends StatelessWidget {
  final List<StoryPlaceholder> stories;

  const StoriesStrip({super.key, required this.stories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 115,
      child: ListView.builder(
        scrollDirection: Axis.horizontal, // Swipe left/right to see more
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        itemCount: stories.length,
        itemBuilder: (context, index) {
          final s = stories[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Each story is a circle with an image (or a letter if no image)
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade400, width: 2),
                    gradient: s.imageUrl != null
                        ? null
                        : LinearGradient(
                            colors: [Colors.orange.shade400, Colors.pink.shade400],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: s.imageUrl != null
                      ? ClipOval(
                          child: Image.network(
                            s.imageUrl!,
                            fit: BoxFit.cover,
                            width: 64,
                            height: 64,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                s.username.isNotEmpty ? s.username[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 24),
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            s.username.isNotEmpty ? s.username[0].toUpperCase() : '?',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                // Username under the circle (cuts off with ... if too long)
                SizedBox(
                  width: 72,
                  child: Text(
                    s.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
