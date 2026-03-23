// POST - Holds info for one post (who posted, what they wrote, the image or video, likes, comments)
// =============================================================================

import '../config/placeholders.dart';

class Post {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final String? imageUrl;
  final String? videoUrl;
  final int likes;
  final int comments;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    this.imageUrl,
    this.videoUrl,
    required this.likes,
    required this.comments,
  });

  // Turn our placeholder data into a Post
  factory Post.fromPlaceholder(FeedPostPlaceholder p) {
    return Post(
      id: p.id,
      authorId: p.username,
      authorName: p.username,
      authorAvatar: p.avatarUrl,
      content: p.caption,
      imageUrl: p.imageUrl,
      videoUrl: p.videoUrl,
      likes: p.likes,
      comments: p.comments,
    );
  }
}
