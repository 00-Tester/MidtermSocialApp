class Comment {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String text;

  const Comment({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.text,
  });

  static Comment fromMap(String id, Map<String, dynamic> data) {
    return Comment(
      id: id,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'unknown',
      authorAvatar: data['authorAvatar'] as String?,
      text: data['text'] as String? ?? '',
    );
  }
}

