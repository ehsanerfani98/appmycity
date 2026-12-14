import 'dart:math';

class GeoUtils {
  /// محاسبه فاصله بین دو نقطه جغرافیایی به متر با فرمول Haversine
  static double distanceInMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadius = 6371000.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) *
            cos(_toRad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRad(double deg) => deg * pi / 180.0;

  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} متر';
    }
    return '${(meters / 1000).toStringAsFixed(1)} کیلومتر';
  }

  /// بررسی تشابه ساده نام دو مکان برای جلوگیری از ثبت تکراری
  static bool areNamesSimilar(String a, String b) {
    final na = _normalizeText(a);
    final nb = _normalizeText(b);
    if (na.isEmpty || nb.isEmpty) return false;
    if (na == nb || na.contains(nb) || nb.contains(na)) return true;

    final wordsA = na.split(' ').where((w) => w.length > 2).toSet();
    final wordsB = nb.split(' ').where((w) => w.length > 2).toSet();
    if (wordsA.isEmpty || wordsB.isEmpty) return false;
    final overlap = wordsA.intersection(wordsB).length;
    return overlap / max(wordsA.length, wordsB.length) >= 0.6;
  }

  static String _normalizeText(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'\s+'), ' ');
  }
}
