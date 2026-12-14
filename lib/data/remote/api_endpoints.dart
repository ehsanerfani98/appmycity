class ApiEndpoints {
  // احراز هویت و حساب کاربری
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String profile = '/users/me';
  static const String updateProfile = '/users/me';
  static const String myPlaces = '/users/me/places';
  static const String myReviews = '/users/me/reviews';

  // استان‌ها و شهرها
  static const String provinces = '/provinces';
  static const String cities = '/cities';

  // دسته‌بندی‌ها
  static const String categories = '/categories';

  // مکان‌ها
  static const String places = '/places';
  static String placeDetail(int id) => '/places/$id';
  static const String nearbyPlaces = '/places/nearby';
  static const String checkDuplicatePlace = '/places/check-duplicate';
  static String uploadPlaceImage(int placeId) => '/places/$placeId/images';

  // نظرات و امتیازدهی
  static String placeReviews(int placeId) => '/places/$placeId/reviews';
  static String reviewById(int reviewId) => '/reviews/$reviewId';
  static String toggleLikeReview(int reviewId) => '/reviews/$reviewId/like';

  // علاقه‌مندی‌ها
  static const String favorites = '/favorites';
  static String toggleFavorite(int placeId) => '/favorites/$placeId';

  // گزارش تخلف و پیشنهاد اصلاح
  static const String reports = '/reports';
  static const String placeEdits = '/place-edits';
}
