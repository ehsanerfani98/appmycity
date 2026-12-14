import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/category_icons.dart';
import '../../data/models/place_model.dart';
import '../../data/models/review_model.dart';
import '../../widgets/rating_stars.dart';
import '../auth/auth_controller.dart';
import 'place_detail_controller.dart';

class PlaceDetailView extends StatelessWidget {
  const PlaceDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlaceDetailController>();
    final currentUserId = Get.find<AuthController>().currentUser.value?.id;

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value && controller.place.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final place = controller.place.value;
        if (place == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('مکان موردنظر یافت نشد')),
          );
        }

        final catColor = CategoryVisuals.parseColor(place.categoryColor);
        final catIcon = CategoryVisuals.getIcon(place.categoryIcon);

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              actions: [
                IconButton(
                  tooltip: 'علاقه‌مندی',
                  icon: Icon(
                    place.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: place.isFavorite ? AppTheme.dangerColor : null,
                  ),
                  onPressed: controller.toggleFavorite,
                ),
                IconButton(
                  tooltip: 'اشتراک‌گذاری',
                  icon: const Icon(Icons.share_rounded),
                  onPressed: controller.sharePlace,
                ),
                PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == 'report') {
                      controller.showReportDialog(targetType: 'place', targetId: place.id);
                    } else if (val == 'edit') {
                      _showSuggestEditDialog(controller);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('پیشنهاد اصلاح اطلاعات'),
                    ),
                    PopupMenuItem(
                      value: 'report',
                      child: Text('گزارش تخلف یا اطلاعات اشتباه'),
                    ),
                  ],
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  place.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                  ),
                ),
                background: _buildHeaderImages(place, catColor, catIcon),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // دسته‌بندی و امتیاز
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(catIcon, size: 15, color: catColor),
                              const SizedBox(width: 5),
                              Text(
                                place.categoryName,
                                style: TextStyle(
                                  color: catColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        RatingStars(rating: place.avgRating, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '${place.avgRating.toStringAsFixed(1)} (${place.reviewCount} نظر)',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // توضیحات
                    Text(
                      place.description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.65,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // اطلاعات تماس و آدرس
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'آدرس',
                              value: place.address,
                            ),
                            if (place.workingHours != null && place.workingHours!.isNotEmpty) ...[
                              const Divider(height: 18),
                              _InfoRow(
                                icon: Icons.access_time_rounded,
                                label: 'ساعات فعالیت',
                                value: place.workingHours!,
                              ),
                            ],
                            if (place.phone != null && place.phone!.isNotEmpty) ...[
                              const Divider(height: 18),
                              InkWell(
                                onTap: controller.callPhone,
                                child: _InfoRow(
                                  icon: Icons.phone_outlined,
                                  label: 'شماره تماس',
                                  value: place.phone!,
                                  isLink: true,
                                ),
                              ),
                            ],
                            if (place.website != null && place.website!.isNotEmpty) ...[
                              const Divider(height: 18),
                              InkWell(
                                onTap: controller.openWebsite,
                                child: _InfoRow(
                                  icon: Icons.language_rounded,
                                  label: 'وب‌سایت / شبکه اجتماعی',
                                  value: place.website!,
                                  isLink: true,
                                ),
                              ),
                            ],
                            if (place.extraInfo != null && place.extraInfo!.isNotEmpty) ...[
                              const Divider(height: 18),
                              _InfoRow(
                                icon: Icons.info_outline_rounded,
                                label: 'اطلاعات تکمیلی',
                                value: place.extraInfo!,
                              ),
                            ],
                            const Divider(height: 18),
                            _InfoRow(
                              icon: Icons.person_outline_rounded,
                              label: 'ثبت‌شده توسط',
                              value: '${place.creatorName} • ${_formatDate(place.createdAt)}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // نقشه کوچک و دکمه مسیریابی
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 160,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(place.latitude, place.longitude),
                            initialZoom: 14.5,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.appmycity.appmycity',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(place.latitude, place.longitude),
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_pin,
                                    color: AppTheme.dangerColor,
                                    size: 38,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: controller.openNavigation,
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('مسیریابی به این مکان'),
                    ),

                    const SizedBox(height: 24),

                    // بخش نظرات و امتیازدهی
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'نظرات کاربران (${controller.reviews.length})',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        TextButton.icon(
                          onPressed: () => _showReviewDialog(controller),
                          icon: const Icon(Icons.rate_review_outlined, size: 18),
                          label: const Text('ثبت نظر'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    if (controller.reviews.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: Column(
                              children: [
                                const Text(
                                  'هنوز نظری برای این مکان ثبت نشده است',
                                  style: TextStyle(color: AppTheme.textSecondary),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => _showReviewDialog(controller),
                                  child: const Text('اولین نظر را ثبت کنید'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ...controller.reviews.map(
                        (review) => _ReviewCard(
                          review: review,
                          isMine: review.userId == currentUserId,
                          onLike: () => controller.toggleHelpfulLike(review.id),
                          onEdit: () => _showReviewDialog(controller, existing: review),
                          onDelete: () => controller.deleteReview(review.id),
                          onReport: () => controller.showReportDialog(
                            targetType: 'review',
                            targetId: review.id,
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeaderImages(PlaceModel place, Color catColor, IconData catIcon) {
    if (place.images.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [catColor, catColor.withOpacity(0.65)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: Center(
          child: Icon(catIcon, size: 72, color: Colors.white.withOpacity(0.85)),
        ),
      );
    }

    return PageView.builder(
      itemCount: place.images.length,
      itemBuilder: (_, idx) {
        final img = place.images[idx];
        if (img.startsWith('http://') || img.startsWith('https://')) {
          return Image.network(img, fit: BoxFit.cover);
        }
        final f = File(img);
        if (f.existsSync()) {
          return Image.file(f, fit: BoxFit.cover);
        }
        return Container(color: catColor);
      },
    );
  }

  void _showReviewDialog(PlaceDetailController controller, {ReviewModel? existing}) {
    final selectedRating = (existing?.rating ?? 5).obs;
    final commentCtrl = TextEditingController(text: existing?.comment ?? '');

    Get.dialog(
      AlertDialog(
        title: Text(existing == null ? 'ثبت نظر و امتیاز' : 'ویرایش نظر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('امتیاز شما از ۱ تا ۵ ستاره:'),
            const SizedBox(height: 8),
            Obx(
              () => RatingStars(
                rating: selectedRating.value.toDouble(),
                size: 32,
                onRatingSelected: (val) => selectedRating.value = val,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'تجربه خود را درباره این مکان بنویسید...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
          ElevatedButton(
            onPressed: () {
              if (commentCtrl.text.trim().isEmpty) {
                Get.snackbar('متن نظر', 'لطفاً متن نظر خود را وارد کنید');
                return;
              }
              Get.back();
              controller.submitReview(
                reviewId: existing?.id,
                rating: selectedRating.value,
                comment: commentCtrl.text,
              );
            },
            child: const Text('ذخیره نظر'),
          ),
        ],
      ),
    );
  }

  void _showSuggestEditDialog(PlaceDetailController controller) {
    final editCtrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('پیشنهاد اصلاح اطلاعات'),
        content: TextField(
          controller: editCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'چه اطلاعاتی نیاز به اصلاح دارد؟ (مثلاً شماره تماس یا ساعت کاری جدید)',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
          ElevatedButton(
            onPressed: () {
              if (editCtrl.text.trim().isEmpty) return;
              Get.back();
              controller.submitEditSuggestion(editCtrl.text);
            },
            child: const Text('ارسال پیشنهاد'),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLink;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppTheme.primaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: isLink ? AppTheme.primaryColor : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final bool isMine;
  final VoidCallback onLike;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReport;

  const _ReviewCard({
    required this.review,
    required this.isMine,
    required this.onLike,
    required this.onEdit,
    required this.onDelete,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final dt = DateTime.tryParse(review.createdAt);
    final dateStr = dt != null
        ? '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}'
        : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.14),
                  child: Text(
                    review.userName.isNotEmpty ? review.userName[0] : 'ک',
                    style: const TextStyle(
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      Text(
                        dateStr,
                        style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                RatingStars(rating: review.rating.toDouble(), size: 15),
                PopupMenuButton<String>(
                  iconSize: 18,
                  onSelected: (val) {
                    if (val == 'edit') onEdit();
                    if (val == 'delete') onDelete();
                    if (val == 'report') onReport();
                  },
                  itemBuilder: (_) => [
                    if (isMine) ...[
                      const PopupMenuItem(value: 'edit', child: Text('ویرایش نظر')),
                      const PopupMenuItem(value: 'delete', child: Text('حذف نظر')),
                    ] else
                      const PopupMenuItem(value: 'report', child: Text('گزارش نظر نامناسب')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              review.comment,
              style: const TextStyle(fontSize: 13.5, height: 1.55),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onLike,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: review.isLikedByMe ? AppTheme.primaryColor : AppTheme.textSecondary,
                ),
                icon: Icon(
                  review.isLikedByMe ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                  size: 16,
                ),
                label: Text('مفید بود (${review.helpfulCount})'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
