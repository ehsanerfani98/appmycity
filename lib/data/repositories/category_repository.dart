import '../../app/config/app_config.dart';
import '../local/database_helper.dart';
import '../models/category_model.dart';
import '../remote/api_client.dart';
import '../remote/api_endpoints.dart';

class CategoryRepository {
  Future<List<CategoryModel>> getAllCategories() async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.categories);
      final list = res.data as List<dynamic>;
      return list.map((e) => CategoryModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'categories',
      where: 'is_active = 1',
      orderBy: 'id ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<List<CategoryModel>> getMainCategories() async {
    final all = await getAllCategories();
    return all.where((c) => c.parentId == null).toList();
  }

  Future<List<CategoryModel>> getSubCategories(int parentId) async {
    final all = await getAllCategories();
    return all.where((c) => c.parentId == parentId).toList();
  }
}
