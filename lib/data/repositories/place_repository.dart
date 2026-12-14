import '../../app/config/app_config.dart';
import '../../app/utils/geo_utils.dart';
import '../local/database_helper.dart';
import '../models/place_model.dart';
import '../remote/api_client.dart';
import '../remote/api_endpoints.dart';

class PlaceRepository {
  Future<List<PlaceModel>> getPlaces({
    int? cityId,
    int? categoryId,
    String? searchQuery,
    int? currentUserId,
    bool includePendingForUser = false,
  }) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(
        ApiEndpoints.places,
        queryParameters: {
          if (cityId != null) 'city_id': cityId,
          if (categoryId != null) 'category_id': categoryId,
          if (searchQuery != null && searchQuery.trim().isNotEmpty) 'q': searchQuery.trim(),
        },
      );
      final list = res.data as List<dynamic>;
      return list.map((e) => PlaceModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final whereParts = <String>[];
    final args = <dynamic>[];

    if (includePendingForUser && currentUserId != null) {
      whereParts.add("(pl.status = 'approved' OR pl.user_id = ?)");
      args.add(currentUserId);
    } else {
      whereParts.add("pl.status = 'approved'");
    }

    if (cityId != null) {
      whereParts.add('pl.city_id = ?');
      args.add(cityId);
    }

    if (categoryId != null) {
      // اگر دسته‌بندی اصلی انتخاب شده باشد، زیرمجموعه‌هایش هم نمایش داده شوند
      whereParts.add('(pl.category_id = ? OR cat.parent_id = ?)');
      args.addAll([categoryId, categoryId]);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      whereParts.add('(pl.name LIKE ? OR pl.address LIKE ? OR pl.description LIKE ? OR cat.name LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    final userIdParam = currentUserId ?? -1;
    final sql = '''
      SELECT pl.*,
        u.display_name AS creator_name,
        c.name AS city_name,
        cat.name AS category_name,
        cat.icon_name AS category_icon,
        cat.color_hex AS category_color,
        EXISTS(SELECT 1 FROM favorites f WHERE f.place_id = pl.id AND f.user_id = ?) AS is_favorite
      FROM places pl
      INNER JOIN users u ON u.id = pl.user_id
      INNER JOIN cities c ON c.id = pl.city_id
      INNER JOIN categories cat ON cat.id = pl.category_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY pl.created_at DESC
    ''';

    final rows = await db.rawQuery(sql, [userIdParam, ...args]);
    final result = <PlaceModel>[];
    for (final row in rows) {
      final placeId = (row['id'] as num).toInt();
      final imgRows = await db.query(
        'place_images',
        where: 'place_id = ?',
        whereArgs: [placeId],
      );
      final imgs = imgRows.map((e) => e['image_path'].toString()).toList();
      result.add(PlaceModel.fromMap(row, images: imgs));
    }
    return result;
  }

  Future<PlaceModel?> getPlaceById(int placeId, {int? currentUserId}) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.placeDetail(placeId));
      return PlaceModel.fromMap(res.data as Map<String, dynamic>);
    }

    final db = await DatabaseHelper.instance.database;
    await db.rawUpdate('UPDATE places SET views_count = views_count + 1 WHERE id = ?', [placeId]);

    final rows = await db.rawQuery('''
      SELECT pl.*,
        u.display_name AS creator_name,
        c.name AS city_name,
        cat.name AS category_name,
        cat.icon_name AS category_icon,
        cat.color_hex AS category_color,
        EXISTS(SELECT 1 FROM favorites f WHERE f.place_id = pl.id AND f.user_id = ?) AS is_favorite
      FROM places pl
      INNER JOIN users u ON u.id = pl.user_id
      INNER JOIN cities c ON c.id = pl.city_id
      INNER JOIN categories cat ON cat.id = pl.category_id
      WHERE pl.id = ?
      LIMIT 1
    ''', [currentUserId ?? -1, placeId]);

    if (rows.isEmpty) return null;
    final imgRows = await db.query('place_images', where: 'place_id = ?', whereArgs: [placeId]);
    final imgs = imgRows.map((e) => e['image_path'].toString()).toList();
    return PlaceModel.fromMap(rows.first, images: imgs);
  }

  Future<List<PlaceModel>> getUserPlaces(int userId) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.myPlaces);
      final list = res.data as List<dynamic>;
      return list.map((e) => PlaceModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT pl.*,
        u.display_name AS creator_name,
        c.name AS city_name,
        cat.name AS category_name,
        cat.icon_name AS category_icon,
        cat.color_hex AS category_color,
        EXISTS(SELECT 1 FROM favorites f WHERE f.place_id = pl.id AND f.user_id = ?) AS is_favorite
      FROM places pl
      INNER JOIN users u ON u.id = pl.user_id
      INNER JOIN cities c ON c.id = pl.city_id
      INNER JOIN categories cat ON cat.id = pl.category_id
      WHERE pl.user_id = ?
      ORDER BY pl.created_at DESC
    ''', [userId, userId]);

    final result = <PlaceModel>[];
    for (final row in rows) {
      final placeId = (row['id'] as num).toInt();
      final imgRows = await db.query('place_images', where: 'place_id = ?', whereArgs: [placeId]);
      result.add(PlaceModel.fromMap(
        row,
        images: imgRows.map((e) => e['image_path'].toString()).toList(),
      ));
    }
    return result;
  }

  Future<List<PlaceModel>> getFavorites(int userId) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.favorites);
      final list = res.data as List<dynamic>;
      return list.map((e) => PlaceModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT pl.*,
        u.display_name AS creator_name,
        c.name AS city_name,
        cat.name AS category_name,
        cat.icon_name AS category_icon,
        cat.color_hex AS category_color,
        1 AS is_favorite
      FROM favorites f
      INNER JOIN places pl ON pl.id = f.place_id
      INNER JOIN users u ON u.id = pl.user_id
      INNER JOIN cities c ON c.id = pl.city_id
      INNER JOIN categories cat ON cat.id = pl.category_id
      WHERE f.user_id = ?
      ORDER BY f.created_at DESC
    ''', [userId]);

    final result = <PlaceModel>[];
    for (final row in rows) {
      final placeId = (row['id'] as num).toInt();
      final imgRows = await db.query('place_images', where: 'place_id = ?', whereArgs: [placeId]);
      result.add(PlaceModel.fromMap(
        row,
        images: imgRows.map((e) => e['image_path'].toString()).toList(),
      ));
    }
    return result;
  }

  Future<bool> toggleFavorite(int userId, int placeId) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.post(ApiEndpoints.toggleFavorite(placeId));
      return (res.data as Map<String, dynamic>)['is_favorite'] == true;
    }

    final db = await DatabaseHelper.instance.database;
    final existing = await db.query(
      'favorites',
      where: 'user_id = ? AND place_id = ?',
      whereArgs: [userId, placeId],
    );
    if (existing.isNotEmpty) {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND place_id = ?',
        whereArgs: [userId, placeId],
      );
      return false;
    } else {
      await db.insert('favorites', {
        'user_id': userId,
        'place_id': placeId,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    }
  }

  /// بررسی وجود مکان تکراری بر اساس نزدیکی مختصات جغرافیایی و تشابه نام (بخش ۸ پروپوزال)
  Future<PlaceModel?> findPotentialDuplicate({
    required int cityId,
    required String name,
    required double latitude,
    required double longitude,
  }) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.post(
        ApiEndpoints.checkDuplicatePlace,
        data: {
          'city_id': cityId,
          'name': name,
          'latitude': latitude,
          'longitude': longitude,
        },
      );
      final data = res.data as Map<String, dynamic>;
      if (data['duplicate'] != null) {
        return PlaceModel.fromMap(data['duplicate'] as Map<String, dynamic>);
      }
      return null;
    }

    final existing = await getPlaces(cityId: cityId);
    for (final place in existing) {
      final dist = GeoUtils.distanceInMeters(
        latitude,
        longitude,
        place.latitude,
        place.longitude,
      );
      final similarName = GeoUtils.areNamesSimilar(name, place.name);
      if (dist <= AppConfig.duplicateDistanceMeters || (dist <= 500 && similarName)) {
        return place;
      }
    }
    return null;
  }

  Future<int> createPlace({
    required int userId,
    required int cityId,
    required int categoryId,
    required String name,
    required String district,
    required String address,
    required double latitude,
    required double longitude,
    required String description,
    String? phone,
    String? website,
    String? workingHours,
    String? extraInfo,
    List<String> imagePaths = const [],
    bool autoApproveOffline = true,
  }) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.post(
        ApiEndpoints.places,
        data: {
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
        },
      );
      final placeId = ((res.data as Map<String, dynamic>)['id'] as num).toInt();
      for (final path in imagePaths) {
        await ApiClient.instance.uploadFile(
          ApiEndpoints.uploadPlaceImage(placeId),
          filePath: path,
        );
      }
      return placeId;
    }

    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now().toIso8601String();
    final placeId = await db.insert('places', {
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
      'status': autoApproveOffline ? 'approved' : 'pending',
      'is_featured': 0,
      'is_hidden_gem': 0,
      'avg_rating': 0.0,
      'review_count': 0,
      'views_count': 1,
      'created_at': now,
    });

    for (final img in imagePaths) {
      await db.insert('place_images', {
        'place_id': placeId,
        'image_path': img,
        'created_at': now,
      });
    }

    return placeId;
  }
}
