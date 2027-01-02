import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../app/routes/app_pages.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final _auth = Get.find<AuthController>();
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Tampil minimal sebentar supaya tidak berkedip
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _worker = ever(_auth.status, _go);
    _go(_auth.status.value);
  }

  void _go(AuthStatus status) {
    if (status == AuthStatus.authenticated) {
      _leave(Routes.home);
    } else if (status == AuthStatus.unauthenticated) {
      _leave(Routes.login);
    }
  }

  void _leave(String route) {
    _worker?.dispose();
    _worker = null;
    Get.offAllNamed(route);
  }

  @override
  void dispose() {
    _worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final half = MediaQuery.sizeOf(context).height / 2;
    return Scaffold(
      body: Stack(
        children: [
          Center(child: Image.asset('assets/images/logo.png', width: 140)),
          Positioned(
            top: half + 64,
            left: 0,
            right: 0,
            child: const Text.rich(
              TextSpan(
                text: 'secondlife.',
                children: [
                  TextSpan(
                    text: 'id',
                    style: TextStyle(color: AppColors.logoRed),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 34, color: AppColors.black),
            ),
          ),
          Positioned(
            bottom: 72,
            left: 0,
            right: 0,
            child: Obx(
              () => _auth.status.value == AuthStatus.offline
                  ? Column(
                      children: [
                        const Text('Tidak bisa terhubung ke server'),
                        TextButton(
                          onPressed: _auth.checkSession,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    )
                  : Center(
                      child: LoadingAnimationWidget.twistingDots(
                        leftDotColor: AppColors.logoRed,
                        rightDotColor: AppColors.logoRed,
                        size: 32,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
