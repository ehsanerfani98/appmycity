class ReviewModel {
  final int id;
  final int placeId;
  final String placeName;
  final int userId;
  final String userName;
  final String? userAvatar;
  final int rating;
  final String comment;
  final int helpfulCount;
  final bool isLikedByMe;
  final String createdAt;

  ReviewModel({
    required this.id,
    required this.placeId,
    this.placeName = '',
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    this.helpfulCount = 0,
    this.isLikedByMe = false,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: (map['id'] as num).toInt(),
      placeId: (map['place_id'] as num).toInt(),
      placeName: map['place_name']?.toString() ?? '',
      userId: (map['user_id'] as num).toInt(),
      userName: map['user_name']?.toString() ?? 'کاربر',
      userAvatar: map['user_avatar']?.toString(),
      rating: (map['rating'] as num).toInt(),
      comment: map['comment']?.toString() ?? '',
      helpfulCount: map['helpful_count'] != null ? (map['helpful_count'] as num).toInt() : 0,
      isLikedByMe: (map['is_liked_by_me'] ?? 0) == 1 || map['is_liked_by_me'] == true,
      createdAt: map['created_at']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toDbMap() => {
        'place_id': placeId,
        'user_id': userId,
        'rating': rating,
        'comment': comment,
        'helpful_count': helpfulCount,
        'created_at': createdAt,
      };
}

class ReportModel {
  final int? id;
  final String targetType; // 'place' or 'review'
  final int targetId;
  final int userId;
  final String reason;
  final String? details;
  final String createdAt;

  ReportModel({
    this.id,
    required this.targetType,
    required this.targetId,
    required this.userId,
    required this.reason,
    this.details,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'target_type': targetType,
        'target_id': targetId,
        'user_id': userId,
        'reason': reason,
        'details': details,
        'created_at': createdAt,
      };
}

class PlaceEditSuggestion {
  final int? id;
  final int placeId;
  final int userId;
  final String suggestedChanges;
  final String createdAt;

  PlaceEditSuggestion({
    this.id,
    required this.placeId,
    required this.userId,
    required this.suggestedChanges,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'place_id': placeId,
        'user_id': userId,
        'suggested_changes': suggestedChanges,
        'created_at': createdAt,
      };
}
