import '../../app/config/app_config.dart';
import '../local/database_helper.dart';
import '../models/city_model.dart';
import '../remote/api_client.dart';
import '../remote/api_endpoints.dart';

class CityRepository {
  Future<List<ProvinceModel>> getProvinces() async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.provinces);
      final list = res.data as List<dynamic>;
      return list.map((e) => ProvinceModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('provinces', orderBy: 'name ASC');
    return rows.map(ProvinceModel.fromMap).toList();
  }

  Future<List<CityModel>> getCities({int? provinceId, String? query}) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(
        ApiEndpoints.cities,
        queryParameters: {
          if (provinceId != null) 'province_id': provinceId,
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        },
      );
      final list = res.data as List<dynamic>;
      return list.map((e) => CityModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final whereParts = <String>['c.is_active = 1'];
    final args = <dynamic>[];

    if (provinceId != null) {
      whereParts.add('c.province_id = ?');
      args.add(provinceId);
    }
    if (query != null && query.trim().isNotEmpty) {
      whereParts.add('(c.name LIKE ? OR p.name LIKE ?)');
      final q = '%${query.trim()}%';
      args.addAll([q, q]);
    }

    final sql = '''
      SELECT c.*, p.name AS province_name,
        (SELECT COUNT(*) FROM places pl WHERE pl.city_id = c.id AND pl.status = 'approved') AS places_count
      FROM cities c
      INNER JOIN provinces p ON p.id = c.province_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY places_count DESC, c.name ASC
    ''';

    final rows = await db.rawQuery(sql, args);
    return rows.map(CityModel.fromMap).toList();
  }

  Future<CityModel?> getCityById(int cityId) async {
    final cities = await getCities();
    for (final c in cities) {
      if (c.id == cityId) return c;
    }
    return null;
  }
}
