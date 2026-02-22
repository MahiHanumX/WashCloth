class Category {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? image;
  final bool? isActive;
  final Category? parent;
  final Map<String, dynamic>? metadata;
  final String? createdAt;
  final String? updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.image,
    this.isActive,
    this.parent,
    this.metadata,
    this.createdAt,
    this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      isActive: json['isActive'] as bool?,
      parent: json['parent'] != null ? Category.fromJson(json['parent']) : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }
}
