import '../../app/config/app_config.dart';
import '../local/database_helper.dart';
import '../models/review_model.dart';
import '../remote/api_client.dart';
import '../remote/api_endpoints.dart';

class ReportRepository {
  static const List<String> placeReportReasons = [
    'مکان تکراری',
    'آدرس اشتباه',
    'مکان تعطیل‌شده',
    'اطلاعات نادرست',
    'تصاویر نامناسب',
    'محتوای تبلیغاتی و اسپم',
  ];

  static const List<String> reviewReportReasons = [
    'نظر توهین‌آمیز یا غیرواقعی',
    'محتوای تبلیغاتی و اسپم',
    'اطلاعات نادرست',
  ];

  Future<void> submitReport(ReportModel report) async {
    if (AppConfig.useRemoteApi) {
      await ApiClient.instance.post(ApiEndpoints.reports, data: report.toMap());
      return;
    }

    final db = await DatabaseHelper.instance.database;
    await db.insert('reports', report.toMap());
  }

  Future<void> submitPlaceEditSuggestion(PlaceEditSuggestion suggestion) async {
    if (AppConfig.useRemoteApi) {
      await ApiClient.instance.post(ApiEndpoints.placeEdits, data: suggestion.toMap());
      return;
    }

    final db = await DatabaseHelper.instance.database;
    await db.insert('place_edits', suggestion.toMap());
  }
}
