import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';

const _template = '(jawaban disini)';

const _sections = [
  (
    'UMUM',
    [
      ('Apa itu SecondLife.id?', _template),
      ('Bagaimana AI menghitung estimasi harga?', _template),
      (
        'Apakah hasil estimasi AI selalu pasti?',
        'Tidak, angka yang muncul bukanlah harga mati. Hasil ini dirancang '
            'sebagai acuan awal sebelum terjadi deal, sehingga Anda punya '
            'gambaran pasar yang jelas. Nilai akhir tetap bergantung pada '
            'pengecekan kelengkapan, kondisi minus tersembunyi, serta proses '
            'negosiasi di lapangan.',
      ),
    ],
  ),
  (
    'TRANSAKSI & KEAMANAN',
    [
      ('Apakah data foto dan riwayat aman?', _template),
      ('Kenapa riwayat hitungan terasa berat?', _template),
      ('Tips aman transaksi barang bekas?', _template),
      ('Bagaimana cara mengubah tema bawaan?', _template),
    ],
  ),
  (
    'BANTUAN & LAPORAN',
    [('Bagaimana kalau estimasi terasa meleset jauh?', _template)],
  ),
];

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        centerTitle: true,
        title: const Text(
          'FAQ',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.chevron_left),
          style: IconButton.styleFrom(backgroundColor: AppColors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(
              'Temukan panduan membaca estimasi harga dan menjaga transaksi '
              'tetap aman.',
              style: TextStyle(fontSize: 12),
            ),
            for (final (title, items) in _sections) ...[
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 10),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (question, answer) in items)
                      ExpansionTile(
                        shape: const Border(),
                        iconColor: AppColors.hint,
                        collapsedIconColor: AppColors.hint,
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        title: Text(
                          question,
                          style: const TextStyle(fontSize: 12),
                        ),
                        children: [
                          Text(
                            answer,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
