enum DataSourceMode {
  offlineSqlite,
  remoteApi,
}

class AppConfig {
  /// حالت پیش‌فرض برای تست آفلاین روی SQLite تنظیم شده است.
  /// برای اتصال به سرور واقعی، کافیست این مقدار را به [DataSourceMode.remoteApi] تغییر دهید
  /// یا از بخش تنظیمات داخل پروفایل برنامه آن را سوییچ کنید.
  static DataSourceMode dataSourceMode = DataSourceMode.offlineSqlite;

  /// آدرس پایه سرور مرکزی (Backend API)
  static String apiBaseUrl = 'https://api.appmycity.ir/api/v1';

  /// کد یک‌بارمصرف آزمایشی در حالت آفلاین
  static const String demoOtpCode = '12345';

  /// حداقل فاصله به متر برای هشدار ثبت مکان تکراری
  static const double duplicateDistanceMeters = 100.0;

  /// تایم‌اوت درخواست‌های شبکه
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static bool get isOffline => dataSourceMode == DataSourceMode.offlineSqlite;
  static bool get useRemoteApi => dataSourceMode == DataSourceMode.remoteApi;
}
