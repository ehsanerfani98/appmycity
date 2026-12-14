import 'package:shared_preferences/shared_preferences.dart';
import '../../app/config/app_config.dart';
import '../local/database_helper.dart';
import '../models/user_model.dart';
import '../remote/api_client.dart';
import '../remote/api_endpoints.dart';

class AuthRepository {
  static const _currentUserIdKey = 'current_user_id';
  static const _selectedCityIdKey = 'selected_city_id';

  Future<bool> sendOtp(String phone) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.post(
        ApiEndpoints.sendOtp,
        data: {'phone': phone},
      );
      return res.statusCode == 200 || res.statusCode == 201;
    }
    // در حالت تست آفلاین، کد تایید همیشه 12345 است
    await Future.delayed(const Duration(milliseconds: 350));
    return true;
  }

  Future<UserModel?> verifyOtp(String phone, String code) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.post(
        ApiEndpoints.verifyOtp,
        data: {'phone': phone, 'code': code},
      );
      final data = res.data as Map<String, dynamic>;
      if (data['token'] != null) {
        await ApiClient.instance.saveToken(data['token'].toString());
      }
      final user = UserModel.fromMap(data['user'] as Map<String, dynamic>);
      await _persistSession(user.id, user.cityId);
      return user;
    }

    if (code.trim() != AppConfig.demoOtpCode) {
      return null;
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
      limit: 1,
    );

    UserModel user;
    if (rows.isNotEmpty) {
      user = UserModel.fromMap(rows.first);
    } else {
      final now = DateTime.now().toIso8601String();
      final id = await db.insert('users', {
        'phone': phone,
        'display_name': 'شهروند جدید',
        'city_id': null,
        'created_at': now,
      });
      user = UserModel(
        id: id,
        phone: phone,
        displayName: 'شهروند جدید',
        createdAt: now,
      );
    }

    await _persistSession(user.id, user.cityId);
    return user;
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_currentUserIdKey);
    if (userId == null) return null;

    if (AppConfig.useRemoteApi) {
      try {
        final res = await ApiClient.instance.get(ApiEndpoints.profile);
        return UserModel.fromMap(res.data as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel> updateProfile({
    required int userId,
    required String displayName,
    String? avatarPath,
    int? cityId,
  }) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.put(
        ApiEndpoints.updateProfile,
        data: {
          'display_name': displayName,
          if (avatarPath != null) 'avatar_path': avatarPath,
          if (cityId != null) 'city_id': cityId,
        },
      );
      final updated = UserModel.fromMap(res.data as Map<String, dynamic>);
      await _persistSession(updated.id, updated.cityId);
      return updated;
    }

    final db = await DatabaseHelper.instance.database;
    final updateData = <String, dynamic>{
      'display_name': displayName,
    };
    if (avatarPath != null) updateData['avatar_path'] = avatarPath;
    if (cityId != null) updateData['city_id'] = cityId;

    await db.update(
      'users',
      updateData,
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (cityId != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_selectedCityIdKey, cityId);
    }

    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId]);
    return UserModel.fromMap(rows.first);
  }

  Future<void> saveSelectedCityId(int cityId, {int? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_selectedCityIdKey, cityId);
    if (userId != null) {
      if (AppConfig.useRemoteApi) {
        await ApiClient.instance.put(
          ApiEndpoints.updateProfile,
          data: {'city_id': cityId},
        );
      } else {
        final db = await DatabaseHelper.instance.database;
        await db.update(
          'users',
          {'city_id': cityId},
          where: 'id = ?',
          whereArgs: [userId],
        );
      }
    }
  }

  Future<int?> getSelectedCityId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_selectedCityIdKey);
  }

  Future<void> _persistSession(int userId, int? cityId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentUserIdKey, userId);
    if (cityId != null) {
      await prefs.setInt(_selectedCityIdKey, cityId);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
    await prefs.remove(_selectedCityIdKey);
    await ApiClient.instance.clearToken();
  }
}
