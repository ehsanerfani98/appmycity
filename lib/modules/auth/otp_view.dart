import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/config/app_config.dart';
import '../../app/theme/app_theme.dart';
import 'auth_controller.dart';

class OtpView extends StatefulWidget {
  const OtpView({super.key});

  @override
  State<OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<OtpView> {
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('تأیید شماره موبایل')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Obx(
                () => Text(
                  'کد ۵ رقمی ارسال‌شده به شماره ${authCtrl.pendingPhone.value} را وارد کنید:',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
              if (AppConfig.isOffline) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: const Text(
                    'کد آزمایشی در حالت تست آفلاین: ${AppConfig.demoOtpCode}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              TextField(
                controller: _codeCtrl,
                keyboardType: TextInputType.number,
                maxLength: 5,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 22,
                  letterSpacing: 12,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  hintText: '-----',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => ElevatedButton(
                  onPressed: authCtrl.isLoading.value
                      ? null
                      : () => authCtrl.verifyOtp(_codeCtrl.text),
                  child: authCtrl.isLoading.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('تأیید و ورود'),
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => TextButton(
                  onPressed: authCtrl.resendSeconds.value == 0
                      ? () => authCtrl.requestOtp(authCtrl.pendingPhone.value)
                      : null,
                  child: Text(
                    authCtrl.resendSeconds.value > 0
                        ? 'ارسال مجدد کد تا ${authCtrl.resendSeconds.value} ثانیه دیگر'
                        : 'ارسال مجدد کد تأیید',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
