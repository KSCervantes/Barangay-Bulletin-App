class Post {
  final String id;
  final String title;
  final String description;
  final List<String> imageUrls;
  final String? imageUrl;
  final String category;
  final String postedBy;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrls,
    this.imageUrl,
    required this.category,
    required this.postedBy,
    required this.createdAt,
  });

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      imageUrls:
          map['image_urls'] != null
              ? List<String>.from(map['image_urls']) // ✅ Convert properly
              : [],
      category: map['category'],
      postedBy: map['posted_by'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
