class ServiceModel {
  final String id;
  final String name;
  final String code;
  final String? description;
  final String? duration;
  final String? serviceRunTime;
  final String? days;
  final String? months;
  final String? years;
  final String? image;
  final bool? isActive;
  final ServiceCategory? category;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ServiceModel({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    this.duration,
    this.serviceRunTime,
    this.days,
    this.months,
    this.years,
    this.image,
    this.isActive,
    this.category,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      description: json['description'] as String?,
      duration: json['duration'] as String?,
      serviceRunTime: json['serviceRunTime'] as String?,
      days: json['days'] as String?,
      months: json['months'] as String?,
      years: json['years'] as String?,
      image: json['image'] as String?,
      isActive: json['isActive'] as bool?,
      category: json['category'] != null
          ? ServiceCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}

class ServiceCategory {
  final String id;
  final String name;

  ServiceCategory({required this.id, required this.name});

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}
