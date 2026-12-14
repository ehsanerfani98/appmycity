class UserModel {
  final int id;
  final String phone;
  final String displayName;
  final String? avatarPath;
  final int? cityId;
  final String createdAt;

  UserModel({
    required this.id,
    required this.phone,
    required this.displayName,
    this.avatarPath,
    this.cityId,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: (map['id'] as num).toInt(),
      phone: map['phone']?.toString() ?? '',
      displayName: map['display_name']?.toString() ?? 'کاربر شهر من',
      avatarPath: map['avatar_path']?.toString(),
      cityId: map['city_id'] != null ? (map['city_id'] as num).toInt() : null,
      createdAt: map['created_at']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone': phone,
      'display_name': displayName,
      'avatar_path': avatarPath,
      'city_id': cityId,
      'created_at': createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? phone,
    String? displayName,
    String? avatarPath,
    int? cityId,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      displayName: displayName ?? this.displayName,
      avatarPath: avatarPath ?? this.avatarPath,
      cityId: cityId ?? this.cityId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
