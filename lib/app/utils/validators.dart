class Validators {
  static String normalizePhone(String input) {
    const persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = input.trim().replaceAll(' ', '').replaceAll('-', '');
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll(persianDigits[i], '$i');
      result = result.replaceAll(arabicDigits[i], '$i');
    }
    if (result.startsWith('+98')) {
      result = '0${result.substring(3)}';
    } else if (result.startsWith('0098')) {
      result = '0${result.substring(4)}';
    }
    return result;
  }

  static String? validateIranMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'شماره موبایل را وارد کنید';
    }
    final normalized = normalizePhone(value);
    final regex = RegExp(r'^09\d{9}$');
    if (!regex.hasMatch(normalized)) {
      return 'شماره موبایل معتبر نیست (مثال: 09123456789)';
    }
    return null;
  }

  static String maskPhone(String phone) {
    final normalized = normalizePhone(phone);
    if (normalized.length < 7) return '****';
    return '${normalized.substring(0, 4)}***${normalized.substring(normalized.length - 4)}';
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName نمی‌تواند خالی باشد';
    }
    return null;
  }
}
