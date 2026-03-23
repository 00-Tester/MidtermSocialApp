// POST CARD - One post (profile pic, username, image or video, like/comment/send/bookmark)
// =============================================================================

import 'package:flutter/material.dart';
import '../models/post.dart';
import 'video_post_widget.dart';

void _showTransientBottomNotice(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(milliseconds: 2000),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.paddingOf(context).bottom + 12,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}

class InstagramPostCard extends StatelessWidget {
  final Post post;
  final String? currentUserId;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onPostTap;
  final VoidCallback? onCommentTap;
  final bool isLiked;
  final VoidCallback? onLikeChanged;
  final bool isSaved;
  final VoidCallback? onSaveChanged;
  final VoidCallback? onSendTap;
  final VoidCallback? onLikeCountTap;

  const InstagramPostCard({
    super.key,
    required this.post,
    this.currentUserId,
    this.onAuthorTap,
    this.onPostTap,
    this.onCommentTap,
    this.isLiked = false,
    this.onLikeChanged,
    this.isSaved = false,
    this.onSaveChanged,
    this.onSendTap,
    this.onLikeCountTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        if (post.imageUrl != null)
          InkWell(
            onTap: onPostTap,
            borderRadius: BorderRadius.circular(12),
            child: _buildImage(),
          ),
        if (post.videoUrl != null)
          InkWell(
            onTap: onPostTap,
            borderRadius: BorderRadius.circular(12),
            child: VideoPostWidget(videoUrl: post.videoUrl!),
          ),
        _buildActions(context),
        if (post.content.isNotEmpty)
          InkWell(
            onTap: onPostTap,
            borderRadius: BorderRadius.circular(12),
            child: _buildCaption(),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAuthorTap,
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
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return _avatarPlaceholder();
                        },
                        errorBuilder: (_, __, ___) => _avatarPlaceholder(),
                      ),
                    )
                  : _avatarPlaceholder(),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onAuthorTap,
              child: Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return SizedBox(
      width: double.infinity,
      child: Image.network(
        post.imageUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return AspectRatio(
            aspectRatio: 1,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return AspectRatio(
            aspectRatio: 1,
            child: Container(
              color: Colors.grey.shade200,
              child: const Center(child: Icon(Icons.broken_image, size: 48)),
            ),
          );
        },
      ),
    );
  }

  Widget _avatarPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: Icon(Icons.person, size: 20, color: Colors.grey.shade600),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? Colors.red : null,
            ),
            onPressed: onLikeChanged ?? () {},
          ),
          if (post.likes > 0)
            onLikeCountTap != null
                ? InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onLikeCountTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      child: Text(
                        '${post.likes}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    child: Text(
                      '${post.likes}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              if (onCommentTap != null) {
                onCommentTap!();
                return;
              }
              if (currentUserId == null) {
                _showTransientBottomNotice(context, 'Log in to add comments.');
              } else {
                _showTransientBottomNotice(context, 'Comments are not available yet.');
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.send_outlined),
            onPressed: onSendTap,
          ),
          const Spacer(),
          IconButton(
            icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: onSaveChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildCaption() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(text: '${post.authorName} ', style: const TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: post.content),
          ],
        ),
      ),
    );
  }
}
