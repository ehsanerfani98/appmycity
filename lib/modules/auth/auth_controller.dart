import 'dart:async';
import 'package:get/get.dart';
import '../../app/config/app_config.dart';
import '../../app/routes/app_routes.dart';
import '../../app/utils/validators.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString pendingPhone = ''.obs;
  final RxInt resendSeconds = 0.obs;
  Timer? _resendTimer;

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }

  Future<void> checkSession() async {
    await Future.delayed(const Duration(milliseconds: 600));
    final user = await _authRepo.getCurrentUser();
    currentUser.value = user;

    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    final cityId = user.cityId ?? await _authRepo.getSelectedCityId();
    if (cityId == null) {
      Get.offAllNamed(AppRoutes.citySelection);
    } else {
      Get.offAllNamed(AppRoutes.mainShell);
    }
  }

  Future<void> requestOtp(String rawPhone) async {
    final phone = Validators.normalizePhone(rawPhone);
    isLoading.value = true;
    try {
      final ok = await _authRepo.sendOtp(phone);
      if (ok) {
        pendingPhone.value = phone;
        _startResendTimer();
        Get.toNamed(AppRoutes.otp);
        if (AppConfig.isOffline) {
          Get.snackbar(
            'حالت تست آفلاین',
            'کد تأیید آزمایشی شما: ${AppConfig.demoOtpCode}',
            duration: const Duration(seconds: 5),
          );
        }
      } else {
        Get.snackbar('خطا', 'ارسال کد تأیید انجام نشد. لطفاً دوباره تلاش کنید.');
      }
    } catch (e) {
      Get.snackbar('خطا در اتصال', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String code) async {
    isLoading.value = true;
    try {
      final user = await _authRepo.verifyOtp(pendingPhone.value, code);
      if (user == null) {
        Get.snackbar(
          'کد نامعتبر',
          AppConfig.isOffline
              ? 'کد واردشده اشتباه است. کد آزمایشی: ${AppConfig.demoOtpCode}'
              : 'کد تأیید واردشده صحیح نیست.',
        );
        return;
      }
      currentUser.value = user;
      if (user.cityId == null) {
        Get.offAllNamed(AppRoutes.citySelection);
      } else {
        Get.offAllNamed(AppRoutes.mainShell);
      }
    } catch (e) {
      Get.snackbar('خطا', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile({
    required String displayName,
    String? avatarPath,
    int? cityId,
  }) async {
    final user = currentUser.value;
    if (user == null) return;
    isLoading.value = true;
    try {
      final updated = await _authRepo.updateProfile(
        userId: user.id,
        displayName: displayName,
        avatarPath: avatarPath,
        cityId: cityId,
      );
      currentUser.value = updated;
      Get.snackbar('موفق', 'اطلاعات حساب کاربری به‌روزرسانی شد');
    } catch (e) {
      Get.snackbar('خطا', 'ذخیره اطلاعات با مشکل مواجه شد: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSelectedCity(int cityId) async {
    final user = currentUser.value;
    await _authRepo.saveSelectedCityId(cityId, userId: user?.id);
    if (user != null) {
      currentUser.value = user.copyWith(cityId: cityId);
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    resendSeconds.value = 60;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value--;
      }
    });
  }
}
