import '../../app/config/app_config.dart';
import '../local/database_helper.dart';
import '../models/review_model.dart';
import '../remote/api_client.dart';
import '../remote/api_endpoints.dart';

class ReviewRepository {
  Future<List<ReviewModel>> getReviewsForPlace(int placeId, {int? currentUserId}) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.placeReviews(placeId));
      final list = res.data as List<dynamic>;
      return list.map((e) => ReviewModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT r.*,
        u.display_name AS user_name,
        u.avatar_path AS user_avatar,
        p.name AS place_name,
        EXISTS(SELECT 1 FROM review_likes rl WHERE rl.review_id = r.id AND rl.user_id = ?) AS is_liked_by_me
      FROM reviews r
      INNER JOIN users u ON u.id = r.user_id
      INNER JOIN places p ON p.id = r.place_id
      WHERE r.place_id = ?
      ORDER BY r.created_at DESC
    ''', [currentUserId ?? -1, placeId]);

    return rows.map(ReviewModel.fromMap).toList();
  }

  Future<List<ReviewModel>> getUserReviews(int userId) async {
    if (AppConfig.useRemoteApi) {
      final res = await ApiClient.instance.get(ApiEndpoints.myReviews);
      final list = res.data as List<dynamic>;
      return list.map((e) => ReviewModel.fromMap(e as Map<String, dynamic>)).toList();
    }

    final db = await DatabaseHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT r.*,
        u.display_name AS user_name,
        u.avatar_path AS user_avatar,
        p.name AS place_name,
        0 AS is_liked_by_me
      FROM reviews r
      INNER JOIN users u ON u.id = r.user_id
      INNER JOIN places p ON p.id = r.place_id
      WHERE r.user_id = ?
      ORDER BY r.created_at DESC
    ''', [userId]);

    return rows.map(ReviewModel.fromMap).toList();
  }

  Future<void> addOrUpdateReview({
    int? reviewId,
    required int placeId,
    required int userId,
    required int rating,
    required String comment,
  }) async {
    if (AppConfig.useRemoteApi) {
      if (reviewId != null) {
        await ApiClient.instance.put(
          ApiEndpoints.reviewById(reviewId),
          data: {'rating': rating, 'comment': comment},
        );
      } else {
        await ApiClient.instance.post(
          ApiEndpoints.placeReviews(placeId),
          data: {'rating': rating, 'comment': comment},
        );
      }
      return;
    }

    final db = await DatabaseHelper.instance.database;
    if (reviewId != null) {
      await db.update(
        'reviews',
        {'rating': rating, 'comment': comment},
        where: 'id = ? AND user_id = ?',
        whereArgs: [reviewId, userId],
      );
    } else {
      await db.insert('reviews', {
        'place_id': placeId,
        'user_id': userId,
        'rating': rating,
        'comment': comment,
        'helpful_count': 0,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    await _recalculatePlaceRating(placeId);
  }

  Future<void> deleteReview(int reviewId, int placeId, int userId) async {
    if (AppConfig.useRemoteApi) {
      await ApiClient.instance.delete(ApiEndpoints.reviewById(reviewId));
      return;
    }

    final db = await DatabaseHelper.instance.database;
    await db.delete(
      'reviews',
      where: 'id = ? AND user_id = ?',
      whereArgs: [reviewId, userId],
    );
    await _recalculatePlaceRating(placeId);
  }

  Future<void> toggleHelpfulLike(int reviewId, int userId) async {
    if (AppConfig.useRemoteApi) {
      await ApiClient.instance.post(ApiEndpoints.toggleLikeReview(reviewId));
      return;
    }

    final db = await DatabaseHelper.instance.database;
    final existing = await db.query(
      'review_likes',
      where: 'review_id = ? AND user_id = ?',
      whereArgs: [reviewId, userId],
    );
    if (existing.isNotEmpty) {
      await db.delete(
        'review_likes',
        where: 'review_id = ? AND user_id = ?',
        whereArgs: [reviewId, userId],
      );
      await db.rawUpdate(
        'UPDATE reviews SET helpful_count = MAX(0, helpful_count - 1) WHERE id = ?',
        [reviewId],
      );
    } else {
      await db.insert('review_likes', {'review_id': reviewId, 'user_id': userId});
      await db.rawUpdate(
        'UPDATE reviews SET helpful_count = helpful_count + 1 WHERE id = ?',
        [reviewId],
      );
    }
  }

  Future<void> _recalculatePlaceRating(int placeId) async {
    final db = await DatabaseHelper.instance.database;
    final stats = await db.rawQuery(
      'SELECT COUNT(*) AS cnt, AVG(rating) AS avg_r FROM reviews WHERE place_id = ?',
      [placeId],
    );
    final cnt = (stats.first['cnt'] as num?)?.toInt() ?? 0;
    final avg = (stats.first['avg_r'] as num?)?.toDouble() ?? 0.0;
    await db.update(
      'places',
      {
        'review_count': cnt,
        'avg_rating': double.parse(avg.toStringAsFixed(1)),
      },
      where: 'id = ?',
      whereArgs: [placeId],
    );
  }
}
