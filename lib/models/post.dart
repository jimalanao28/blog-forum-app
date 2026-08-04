class Post {
  final String id;
  final String userId;
  final String title;
  final String content;
  final DateTime createdAt;
  final List<String> imageUrls;
  final String? authorName;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.imageUrls,
    this.authorName,
  });

  factory Post.fromMap(
    Map<String, dynamic> map,
    List<String> images, {
    String? authorName,
  }) {
    return Post(
      id: map['id'],
      userId: map['user_id'],
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['created_at']),
      imageUrls: images,
      authorName: authorName,
    );
  }
}
