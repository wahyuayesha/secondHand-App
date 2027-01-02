import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_pages.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/presentation/pages/profile_view.dart';
import '../controllers/collection_controller.dart';
import '../controllers/home_controller.dart';
import '../widgets/activity_list.dart';
import '../widgets/floating_nav_bar.dart';
import 'collection_view.dart';

/// Beranda dengan mode Pembeli dan Penjual. Data masih contoh.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _auth = Get.find<AuthController>();
  late final Worker _worker;
  bool _isSeller = false;
  int _tab = 0;
  void _openCollection(bool? filter) {
    Get.find<CollectionController>().open(filter);
    setState(() => _tab = 2);
  }

  @override
  void initState() {
    super.initState();
    _worker = ever(_auth.status, (status) {
      if (status == AuthStatus.unauthenticated) Get.offAllNamed(Routes.login);
    });
  }

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: _tab,
                sizing: StackFit.expand,
                children: [
                  SingleChildScrollView(
                    // Ruang agar isi terbawah tidak tertutup navbar
                    padding: EdgeInsets.only(bottom: 130 + bottom),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_header(), _content()],
                    ),
                  ),
                  const ProfileView(),
                  const CollectionView(),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 16 + bottom,
              child: FloatingNavBar(
                index: _tab,
                onHomeTap: () {
                  setState(() => _tab = 0);
                  Get.find<HomeController>().load();
                },
                onProfileTap: () => setState(() => _tab = 1),
                onCollectionTap: () => _openCollection(null),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.paddingOf(context).top + 24,
        24,
        24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat Datang Kembali!',
                      style: TextStyle(color: AppColors.white, fontSize: 12),
                    ),
                    Obx(
                      () => Text(
                        'Halo, ${_auth.user.value?.displayName ?? ''}!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _roundIcon(Icons.headset_mic_outlined),
              const SizedBox(width: 6),
              Badge(
                smallSize: 8,
                offset: const Offset(-9, 9),
                child: _roundIcon(Icons.notifications_none),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _modeSwitch(),
        ],
      ),
    );
  }

  Widget _roundIcon(IconData icon) => CircleAvatar(
    radius: 18,
    backgroundColor: AppColors.white,
    child: Icon(icon, size: 19, color: AppColors.textPrimary),
  );

  Widget _modeSwitch() {
    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: _isSeller ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _modeButton('Pembeli', false),
              _modeButton('Penjual', true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeButton(String label, bool seller) {
    final selected = _isSeller == seller;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _isSeller = seller),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.textPrimary : AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _warning(),
                const SizedBox(height: 16),
                _title(_isSeller ? 'Alat Penjual' : 'Alat Pembeli'),
                const SizedBox(height: 12),
                if (_isSeller) ...[
                  _tileRow(
                    _tile('book_icon.png', 'Daftar Listing'),
                    _tile('search_icon.png', 'Redaksi IMEI'),
                  ),
                  const SizedBox(height: 12),
                  _tileRow(
                    _tile('guard_icon.png', 'Pengaman'),
                    _tile('laporan_icon.png', 'Laporan'),
                  ),
                ] else
                  _tileRow(
                    _tile('bookmark_icon.png', 'Cek Harga'),
                    _tile('laporan_icon.png', 'Laporan'),
                  ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _title('Aktivitas Terbaru'),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openCollection(_isSeller),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          'Lihat Semua',
                          style: TextStyle(color: AppColors.link, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ActivityList(isSeller: _isSeller),
        ],
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _warning() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.noticeBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: AppColors.shadowSoft, blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.white,
            child: Icon(Icons.info, size: 18, color: AppColors.noticeIcon),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isSeller ? 'Periksa Sebelum Setuju' : 'Cek Sekali Lagi!',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isSeller
                      ? 'Pastikan isi laporan sudah benar sebelum kamu setujui.'
                      : 'AI masih bisa salah. Periksa hasilnya sebelum lanjut.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tileRow(Widget left, Widget right) => Row(
    children: [
      Expanded(child: left),
      const SizedBox(width: 16),
      Expanded(child: right),
    ],
  );

  Widget _tile(String assetName, String label) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset('assets/icons/$assetName'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.hint),
        ],
      ),
    );
  }
}
