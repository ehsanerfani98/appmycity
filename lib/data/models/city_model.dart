class ProvinceModel {
  final int id;
  final String name;

  ProvinceModel({
    required this.id,
    required this.name,
  });

  factory ProvinceModel.fromMap(Map<String, dynamic> map) {
    return ProvinceModel(
      id: (map['id'] as num).toInt(),
      name: map['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
      };
}

class CityModel {
  final int id;
  final int provinceId;
  final String provinceName;
  final String name;
  final double latitude;
  final double longitude;
  final int placesCount;

  CityModel({
    required this.id,
    required this.provinceId,
    this.provinceName = '',
    required this.name,
    required this.latitude,
    required this.longitude,
    this.placesCount = 0,
  });

  factory CityModel.fromMap(Map<String, dynamic> map) {
    return CityModel(
      id: (map['id'] as num).toInt(),
      provinceId: (map['province_id'] as num).toInt(),
      provinceName: map['province_name']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      placesCount: map['places_count'] != null ? (map['places_count'] as num).toInt() : 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'province_id': provinceId,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
      };
}
