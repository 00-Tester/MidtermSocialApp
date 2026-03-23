import 'package:flutter/material.dart';
import '../models/post.dart';

class PostPreviewSheet extends StatelessWidget {
  final Post post;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenComments;

  const PostPreviewSheet({
    super.key,
    required this.post,
    this.onOpenProfile,
    this.onOpenComments,
  });

  @override
  Widget build(BuildContext context) {
    final media = post.imageUrl != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              post.imageUrl!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 320,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey.shade200,
                  height: 320,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (_, __, ___) {
                return Container(
                  color: Colors.grey.shade200,
                  height: 320,
                  child: const Center(child: Icon(Icons.broken_image, size: 48)),
                );
              },
            ),
          )
        : post.videoUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 320,
                  color: Colors.black12,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Container(color: Colors.black12),
                      ),
                      Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Icon(Icons.play_circle_fill, size: 72, color: Colors.black.withValues(alpha: 0.55)),
                    ],
                  ),
                ),
              )
            : const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Row(
              children: [
                GestureDetector(
                  onTap: onOpenProfile,
                  behavior: HitTestBehavior.opaque,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey.shade300,
                    child: post.authorAvatar != null
                        ? ClipOval(
                            child: Image.network(
                              post.authorAvatar!,
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Icon(Icons.person, size: 18, color: Colors.grey.shade600),
                            ),
                          )
                        : Icon(Icons.person, size: 18, color: Colors.grey.shade600),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: onOpenProfile,
                        behavior: HitTestBehavior.opaque,
                        child: Text(
                          post.authorName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${post.likes} likes${post.comments > 0 ? ' • ${post.comments} comments' : ''}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            media,
            const SizedBox(height: 12),
            if (post.content.isNotEmpty) ...[
              Text(
                post.content,
                style: const TextStyle(fontSize: 14, height: 1.3),
              ),
              const SizedBox(height: 10),
            ],
            if (onOpenComments != null || onOpenProfile != null)
              Row(
                children: [
                  if (onOpenComments != null)
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: onOpenComments,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Comments'),
                      ),
                    ),
                  if (onOpenProfile != null) ...[
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: onOpenProfile,
                      child: const Text('View profile'),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

