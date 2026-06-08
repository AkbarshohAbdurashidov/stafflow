import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nexflow/core/widgets/main_background.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../bloc/auth_bloc.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String tempAuthToken;

  const OtpScreen({
    super.key,
    required this.email,
    required this.tempAuthToken,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _otp = '';

  int _resendSeconds = 60;
  bool _canResend = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _focusNode.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _resendSeconds = 60;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _resendSeconds--;
        if (_resendSeconds <= 0) {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  void _onChanged(String value) {
    setState(() => _otp = value);
    if (value.length == 6) _submitOtp();
  }

  void _submitOtp() {
    if (_otp.length != 6) return;
    FocusScope.of(context).unfocus();
    TextInput.finishAutofillContext();

    context.read<AuthBloc>().add(AuthOtpSubmitted(
          tempAuthToken: widget.tempAuthToken,
          otp: _otp,
        ));
  }

  void _showError(String message) {
    if (Platform.isIOS) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Xatolik'),
          content: Text(message),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.isOtpLoading && !current.isOtpLoading,
      listener: (context, state) {
        if (state.isAuthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const DashboardPage()),
            (route) => false,
          );
        } else if (state.otpError != null) {
          _showError(state.otpError!);
          _controller.clear();
          setState(() => _otp = '');
          _focusNode.requestFocus();
        }
      },
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            Focus.of(context).unfocus();
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Colors.transparent,
            body: MainBackground(
              child: Stack(
                children: [
                  Positioned(top: 100, left: -50, child: _circle(250)),
                  Positioned(bottom: 200, right: -20, child: _circle(100)),
                  SafeArea(
                    child: ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: SizedBox(
                          width: size.width,
                          height: size.height,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ── Back button ─────────────────────────────
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 8,
                                  right: 8,
                                  top: 8,
                                ),
                                child: CupertinoButton(
                                  padding: const EdgeInsets.all(8),
                                  onPressed: () => Navigator.pop(context),
                                  child: const Icon(
                                    CupertinoIcons.back,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                              ),

                              // ── Sarlavha ────────────────────────────────
                              const Padding(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  'Tasdiqlash',
                                  style: TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.bold,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24),
                                child: Text(
                                  widget.email,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Padding(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  'Emailingizga yuborilgan kodni kiriting',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white60,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 40),

                              // ── Xato xabari ─────────────────────────────
                              if (state.otpError != null)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      24, 0, 24, 20),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.red,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.error_outline,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            state.otpError!,
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              // ── OTP input ────────────────────────────────
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24),
                                child: GestureDetector(
                                  onTap: () => _focusNode.requestFocus(),
                                  child: AutofillGroup(
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: List.generate(
                                            6,
                                            (i) => _buildVisualBox(i),
                                          ),
                                        ),
                                        Positioned.fill(
                                          child: Opacity(
                                            opacity: 0,
                                            child: TextField(
                                              controller: _controller,
                                              focusNode: _focusNode,
                                              keyboardType:
                                                  TextInputType.number,
                                              autofillHints: const [
                                                AutofillHints.oneTimeCode,
                                              ],
                                              maxLength: 6,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              decoration:
                                                  const InputDecoration(
                                                border: InputBorder.none,
                                                counterText: '',
                                              ),
                                              onChanged: _onChanged,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const Spacer(),

                              // ── Tasdiqlash tugmasi ───────────────────────
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24),
                                child: GestureDetector(
                                  onTap: state.isOtpLoading
                                      ? null
                                      : _submitOtp,
                                  child: Container(
                                    width: double.infinity,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color.fromRGBO(69, 123, 157, 1),
                                          Color.fromRGBO(10, 25, 47, 1),
                                        ],
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: state.isOtpLoading
                                          ? Platform.isIOS
                                              ? const CupertinoActivityIndicator(
                                                  color: Colors.white,
                                                  radius: 12,
                                                )
                                              : const SizedBox(
                                                  width: 24,
                                                  height: 24,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2.5,
                                                  ),
                                                )
                                          : const Text(
                                              'Tasdiqlash',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // ── Qayta yuborish ───────────────────────────
                              Center(
                                child: GestureDetector(
                                  onTap: _canResend
                                      ? () => Navigator.pop(context)
                                      : null,
                                  child: Text(
                                    _canResend
                                        ? 'Qayta kirish'
                                        : 'Qayta yuborish ($_resendSeconds s)',
                                    style: TextStyle(
                                      color: _canResend
                                          ? Colors.white
                                          : Colors.white54,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      decoration: _canResend
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                      decorationColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 48),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVisualBox(int index) {
    final isFilled = _otp.length > index;
    final isActive = _focusNode.hasFocus && _otp.length == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 46,
      height: 58,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? Colors.white
              : isFilled
                  ? const Color.fromRGBO(69, 123, 157, 0.6)
                  : Colors.transparent,
          width: 2,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          isFilled ? _otp[index] : '',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromRGBO(10, 25, 47, 1),
            height: 1,
          ),
        ),
      ),
    );
  }

  Widget _circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color.fromRGBO(114, 148, 168, 1),
        borderRadius: BorderRadius.all(Radius.circular(200)),
      ),
    );
  }
}