class PlaceModel {
  final int id;
  final int userId;
  final String creatorName;
  final int cityId;
  final String cityName;
  final int categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final String name;
  final String district;
  final String address;
  final double latitude;
  final double longitude;
  final String description;
  final String? phone;
  final String? website;
  final String? workingHours;
  final String? extraInfo;
  final String status; // pending, approved, rejected
  final bool isFeatured;
  final bool isHiddenGem;
  final double avgRating;
  final int reviewCount;
  final int viewsCount;
  final bool isFavorite;
  final List<String> images;
  final String createdAt;

  PlaceModel({
    required this.id,
    required this.userId,
    required this.creatorName,
    required this.cityId,
    this.cityName = '',
    required this.categoryId,
    this.categoryName = '',
    this.categoryIcon = 'place',
    this.categoryColor = '#0D9488',
    required this.name,
    this.district = '',
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    this.phone,
    this.website,
    this.workingHours,
    this.extraInfo,
    this.status = 'approved',
    this.isFeatured = false,
    this.isHiddenGem = false,
    this.avgRating = 0.0,
    this.reviewCount = 0,
    this.viewsCount = 0,
    this.isFavorite = false,
    this.images = const [],
    required this.createdAt,
  });

  factory PlaceModel.fromMap(Map<String, dynamic> map, {List<String>? images}) {
    final rawImages = images ??
        (map['images'] is List
            ? (map['images'] as List).map((e) => e.toString()).toList()
            : <String>[]);

    return PlaceModel(
      id: (map['id'] as num).toInt(),
      userId: (map['user_id'] as num).toInt(),
      creatorName: map['creator_name']?.toString() ?? 'شهروند',
      cityId: (map['city_id'] as num).toInt(),
      cityName: map['city_name']?.toString() ?? '',
      categoryId: (map['category_id'] as num).toInt(),
      categoryName: map['category_name']?.toString() ?? '',
      categoryIcon: map['category_icon']?.toString() ?? 'place',
      categoryColor: map['category_color']?.toString() ?? '#0D9488',
      name: map['name']?.toString() ?? '',
      district: map['district']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      description: map['description']?.toString() ?? '',
      phone: map['phone']?.toString(),
      website: map['website']?.toString(),
      workingHours: map['working_hours']?.toString(),
      extraInfo: map['extra_info']?.toString(),
      status: map['status']?.toString() ?? 'approved',
      isFeatured: (map['is_featured'] ?? 0) == 1 || map['is_featured'] == true,
      isHiddenGem: (map['is_hidden_gem'] ?? 0) == 1 || map['is_hidden_gem'] == true,
      avgRating: map['avg_rating'] != null ? (map['avg_rating'] as num).toDouble() : 0.0,
      reviewCount: map['review_count'] != null ? (map['review_count'] as num).toInt() : 0,
      viewsCount: map['views_count'] != null ? (map['views_count'] as num).toInt() : 0,
      isFavorite: (map['is_favorite'] ?? 0) == 1 || map['is_favorite'] == true,
      images: rawImages,
      createdAt: map['created_at']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'user_id': userId,
      'city_id': cityId,
      'category_id': categoryId,
      'name': name,
      'district': district,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'phone': phone,
      'website': website,
      'working_hours': workingHours,
      'extra_info': extraInfo,
      'status': status,
      'is_featured': isFeatured ? 1 : 0,
      'is_hidden_gem': isHiddenGem ? 1 : 0,
      'avg_rating': avgRating,
      'review_count': reviewCount,
      'views_count': viewsCount,
      'created_at': createdAt,
    };
  }

  PlaceModel copyWith({
    bool? isFavorite,
    double? avgRating,
    int? reviewCount,
    int? viewsCount,
    String? status,
    List<String>? images,
  }) {
    return PlaceModel(
      id: id,
      userId: userId,
      creatorName: creatorName,
      cityId: cityId,
      cityName: cityName,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryIcon: categoryIcon,
      categoryColor: categoryColor,
      name: name,
      district: district,
      address: address,
      latitude: latitude,
      longitude: longitude,
      description: description,
      phone: phone,
      website: website,
      workingHours: workingHours,
      extraInfo: extraInfo,
      status: status ?? this.status,
      isFeatured: isFeatured,
      isHiddenGem: isHiddenGem,
      avgRating: avgRating ?? this.avgRating,
      reviewCount: reviewCount ?? this.reviewCount,
      viewsCount: viewsCount ?? this.viewsCount,
      isFavorite: isFavorite ?? this.isFavorite,
      images: images ?? this.images,
      createdAt: createdAt,
    );
  }
}
