class Activity {
  const Activity({
    required this.id,
    required this.isSeller,
    required this.title,
    required this.description,
    required this.isDone,
    this.imageUrl,
    this.createdAt,
  });

  final DateTime? createdAt;

  final String id;
  final bool isSeller;
  final String title;
  final String description;
  final bool isDone;
  final String? imageUrl;
}
