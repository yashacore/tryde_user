import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tryde/features/customer/screens/home_screen.dart';
import 'package:tryde/providers/login_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/color_constants.dart';

import 'package:pinput/pinput.dart';

class OtpScreen extends StatefulWidget {
  final String phone;

  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with TickerProviderStateMixin {
  /// ⭐ ONLY ONE CONTROLLER NOW (Pinput handles everything)
  final TextEditingController _otpController = TextEditingController();

  String? _otpError;
  bool _isComplete = false;

  late final AnimationController _floatController;
  late final Animation<double> _floatAnim;

  Timer? _resendTimer;
  int _secondsLeft = 30;
  bool _canResend = false;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _startResendCountdown();
  }

  // =========================================================

  void _startResendCountdown() {
    _resendTimer?.cancel();

    setState(() {
      _secondsLeft = 30;
      _canResend = false;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _resendTimer?.cancel();
    _floatController.dispose();
    super.dispose();
  }

  // =========================================================
  // VERIFY OTP (UNCHANGED)
  // =========================================================

  void _validateOtp() async {
    final phone = widget.phone;
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter valid OTP")));
      return;
    }

    final provider = context.read<LoginProvider>();

    final success = await provider.verifyOtp(phone: phone, otp: otp);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Login successful")));

      Navigator.push(context, MaterialPageRoute(builder: (_) => HomeScreen()));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.error ?? "Failed")));
    }
  }

  // =========================================================

  void _resendOtp() {
    if (!_canResend) return;
    _startResendCountdown();
  }

  // =========================================================
  // FLOATING BG (UNCHANGED)
  // =========================================================

  Widget _floatingCircle({
    required double size,
    required Color color,
    required double dx,
    required double dy,
  }) {
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(dx + _floatAnim.value, dy - _floatAnim.value / 2),
          child: child,
        );
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size / 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 14,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // UI
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final pinTheme = PinTheme(
      width: 42,
      height: 52,
      textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey300),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          /// floating background (unchanged)
          Positioned.fill(
            child: Stack(
              children: [
                Positioned(
                  left: -30,
                  top: 40,
                  child: _floatingCircle(
                    size: 120,
                    color: Colors.purple.shade100.withOpacity(0.18),
                    dx: 0,
                    dy: 0,
                  ),
                ),
                Positioned(
                  right: -20,
                  top: 160,
                  child: _floatingCircle(
                    size: 90,
                    color: Colors.blue.shade100.withOpacity(0.18),
                    dx: 0,
                    dy: 0,
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 160),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  /// top bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 10.0,
                    ),
                    child: Row(
                      children: [
                        Material(
                          color: Colors.white.withOpacity(0.9),
                          shape: const CircleBorder(),
                          elevation: 4,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios, size: 18),
                            onPressed: () => context.pop(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Enter OTP",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      "OTP sent to +91 ${widget.phone}",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Image.asset(
                      AppConstants.otpBannerPath,
                      height: 160,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// =====================================================
                  /// ⭐⭐⭐ ONLY CHANGE → PINPUT INSTEAD OF 6 TEXTFIELDS ⭐⭐⭐
                  /// =====================================================
                  Center(
                    child: Pinput(
                      controller: _otpController,
                      length: 6,
                      defaultPinTheme: pinTheme,
                      focusedPinTheme: pinTheme.copyWith(
                        decoration: pinTheme.decoration!.copyWith(
                          border: Border.all(color: AppColors.primary),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() => _isComplete = value.length == 6);
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  /// resend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Didn't receive code? "),
                      GestureDetector(
                        onTap: _canResend ? _resendOtp : null,
                        child: Text(
                          _canResend ? "Resend" : "Resend in $_secondsLeft s",
                          style: TextStyle(
                            color: _canResend
                                ? AppColors.primary
                                : Colors.black38,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: ElevatedButton(
                      onPressed: _isComplete ? _validateOtp : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isComplete
                            ? AppColors.primary
                            : AppColors.grey300,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Verify"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
