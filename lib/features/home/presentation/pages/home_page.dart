import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_pages.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

/// Placeholder halaman utama.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _auth = Get.find<AuthController>();
  late final Worker _worker;

  @override
  void initState() {
    super.initState();
    // Berlaku untuk tombol keluar dan sesi yang kedaluwarsa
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Utama'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _auth.logout,
          ),
        ],
      ),
      body: Center(
        child: Obx(() {
          final user = _auth.user.value;
          return Text(
            user == null ? '' : 'Halo, ${user.displayName}\n${user.email}',
            textAlign: TextAlign.center,
          );
        }),
      ),
    );
  }
}
