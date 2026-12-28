import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_pages.dart';
import '../../../../core/constants/app_colors.dart';

/// Onboarding untuk pengguna yang baru mendaftar.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

const _slides = [
  (
    title: 'Identifikasi Produk\ndan Kelengkapan',
    body: 'Kenali kategori maupun model perangkat mu dan dapatkan estimasi '
        'harga dari referensi harga pasar oleh Agen AI',
    button: 'Selanjutnya',
    image: 'assets/images/onboard_1.jpg',
  ),
  (
    title: 'Pencarian Sesuai\nPrioritas',
    body: 'AI Agent membantu menilai kecocokan barang berdasarkan kebutuhan '
        'dan prioritasmu, mulai dari fitur hingga kondisi.',
    button: 'Lanjut',
    image: 'assets/images/onboard_2.jpg',
  ),
  (
    title: 'Pendampingan COD\ndengan Agen',
    body: 'Pastikan barang sesuai deskripsi dan kesepakatan dengan bantuan '
        'AI Agent saat bertemu penjual.',
    button: 'Get Started',
    image: 'assets/images/onboard_3.jpg',
  ),
];

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  void _finish() => Get.offAllNamed(Routes.home);

  void _next() {
    if (_isLast) return _finish();
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _slide(i),
            ),
            if (!_isLast)
              Positioned(
                top: 0,
                right: 12,
                child: SafeArea(
                  child: TextButton(
                    onPressed: _finish,
                    child: const Text(
                      'Skip',
                      style: TextStyle(color: AppColors.white),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dots(),
                    const SizedBox(height: 24),
                    _button(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slide(int i) {
    final slide = _slides[i];

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(slide.image, fit: BoxFit.cover),
        // Gradasi hitam dibuat oleh Flutter, bukan bagian dari gambar
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.transparent, Colors.black],
              stops: [0, 0.45, 0.82],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 144),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 26,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_slides.length, (i) {
        final active = i == _index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.white38,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _button() {
    final radius = BorderRadius.circular(25);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            colors: [AppColors.buttonStart, AppColors.buttonEnd],
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: _next,
          child: Center(
            child: Text(
              _slides[_index].button,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
