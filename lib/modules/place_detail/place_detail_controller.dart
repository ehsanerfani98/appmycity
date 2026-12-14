import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/place_model.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../auth/auth_controller.dart';
import '../favorites/favorites_controller.dart';
import '../home/home_controller.dart';

class PlaceDetailController extends GetxController {
  final PlaceRepository _placeRepo = PlaceRepository();
  final ReviewRepository _reviewRepo = ReviewRepository();
  final ReportRepository _reportRepo = ReportRepository();

  final Rx<PlaceModel?> place = Rx<PlaceModel?>(null);
  final RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  final RxBool isLoading = true.obs;

  late final int placeId;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is int) {
      placeId = arg;
    } else if (arg is PlaceModel) {
      placeId = arg.id;
      place.value = arg;
    } else {
      placeId = 1;
    }
    loadDetail();
  }

  Future<void> loadDetail() async {
    isLoading.value = true;
    try {
      final user = Get.find<AuthController>().currentUser.value;
      place.value = await _placeRepo.getPlaceById(placeId, currentUserId: user?.id);
      reviews.value = await _reviewRepo.getReviewsForPlace(placeId, currentUserId: user?.id);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite() async {
    final user = Get.find<AuthController>().currentUser.value;
    final current = place.value;
    if (user == null || current == null) return;
    final state = await _placeRepo.toggleFavorite(user.id, current.id);
    place.value = current.copyWith(isFavorite: state);
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadData();
    }
    if (Get.isRegistered<FavoritesController>()) {
      Get.find<FavoritesController>().loadFavorites();
    }
  }

  Future<void> sharePlace() async {
    final p = place.value;
    if (p == null) return;
    final text = '''
📍 ${p.name} (${p.categoryName})
🏙 شهر: ${p.cityName}
📌 آدرس: ${p.address}
⭐ امتیاز: ${p.avgRating > 0 ? p.avgRating.toStringAsFixed(1) : 'بدون امتیاز'}
🗺 موقعیت روی نقشه: https://maps.google.com/?q=${p.latitude},${p.longitude}
''';
    await Share.share(text.trim());
  }

  Future<void> openNavigation() async {
    final p = place.value;
    if (p == null) return;
    final geoUri = Uri.parse(
      'geo:${p.latitude},${p.longitude}?q=${p.latitude},${p.longitude}(${Uri.encodeComponent(p.name)})',
    );
    final webUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${p.latitude},${p.longitude}',
    );
    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> callPhone() async {
    final phone = place.value?.phone;
    if (phone == null || phone.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> openWebsite() async {
    final url = place.value?.website;
    if (url == null || url.isEmpty) return;
    final normalized = url.startsWith('http') ? url : 'https://$url';
    final uri = Uri.parse(normalized);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> submitReview({
    int? reviewId,
    required int rating,
    required String comment,
  }) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await _reviewRepo.addOrUpdateReview(
      reviewId: reviewId,
      placeId: placeId,
      userId: user.id,
      rating: rating,
      comment: comment.trim(),
    );
    await loadDetail();
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadData();
    }
    Get.snackbar('ثبت شد', reviewId == null ? 'نظر شما ثبت شد' : 'نظر شما ویرایش شد');
  }

  Future<void> deleteReview(int reviewId) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await _reviewRepo.deleteReview(reviewId, placeId, user.id);
    await loadDetail();
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadData();
    }
    Get.snackbar('حذف شد', 'نظر شما حذف گردید');
  }

  Future<void> toggleHelpfulLike(int reviewId) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await _reviewRepo.toggleHelpfulLike(reviewId, user.id);
    reviews.value = await _reviewRepo.getReviewsForPlace(placeId, currentUserId: user.id);
  }

  Future<void> submitReport({
    required String targetType,
    required int targetId,
    required String reason,
    String? details,
  }) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await _reportRepo.submitReport(
      ReportModel(
        targetType: targetType,
        targetId: targetId,
        userId: user.id,
        reason: reason,
        details: details,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    Get.snackbar('گزارش ثبت شد', 'گزارش شما برای بررسی در پنل مدیریت ارسال گردید');
  }

  Future<void> submitEditSuggestion(String changes) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await _reportRepo.submitPlaceEditSuggestion(
      PlaceEditSuggestion(
        placeId: placeId,
        userId: user.id,
        suggestedChanges: changes.trim(),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    Get.snackbar('پیشنهاد ثبت شد', 'پیشنهاد اصلاح اطلاعات شما ثبت گردید');
  }

  void showReportDialog({required String targetType, required int targetId}) {
    final reasons = targetType == 'place'
        ? ReportRepository.placeReportReasons
        : ReportRepository.reviewReportReasons;
    final selectedReason = reasons.first.obs;
    final detailsCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text(targetType == 'place' ? 'گزارش خطا یا تخلف مکان' : 'گزارش نظر نامناسب'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => Column(
                  children: reasons
                      .map(
                        (r) => RadioListTile<String>(
                          title: Text(r, style: const TextStyle(fontSize: 14)),
                          value: r,
                          groupValue: selectedReason.value,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (val) {
                            if (val != null) selectedReason.value = val;
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: detailsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'توضیحات تکمیلی (اختیاری)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              submitReport(
                targetType: targetType,
                targetId: targetId,
                reason: selectedReason.value,
                details: detailsCtrl.text.trim(),
              );
            },
            child: const Text('ارسال گزارش'),
          ),
        ],
      ),
    );
  }
}
