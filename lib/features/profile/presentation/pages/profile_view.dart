import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_pages.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../widgets/avatar_picker.dart';
import '../widgets/edit_field_sheet.dart';

/// Isi tab Profil.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  AuthController get _auth => Get.find<AuthController>();

  void _editName(BuildContext context) => showEditFieldSheet(
    context,
    title: 'Edit Nama',
    initial: _auth.user.value?.displayName ?? '',
    validate: (v) => v.isEmpty ? 'Nama wajib diisi' : null,
    onSave: (v) => _auth.updateProfile(displayName: v),
  );

  void _editEmail(BuildContext context) => showEditFieldSheet(
    context,
    title: 'Edit Email',
    initial: _auth.user.value?.email ?? '',
    keyboard: TextInputType.emailAddress,
    validate: (v) => GetUtils.isEmail(v) ? null : 'Format email belum benar',
    onSave: (v) => _auth.updateProfile(email: v),
  );

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return ColoredBox(
      color: AppColors.surface,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 130 + padding.bottom),
        child: Stack(
          children: [
            Container(
              height: padding.top + 180,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(48),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, padding.top + 28, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Profil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _summary(),
                  _section('INFO PENGGUNA', [
                    (Icons.person_outline, 'Nama', () => _editName(context)),
                    (Icons.mail_outline, 'Email', () => _editEmail(context)),
                  ]),
                  _section('PENGATURAN', [
                    (Icons.lock_outline, 'Izin & Privasi', null),
                    (Icons.notifications_none, 'Notifikasi', null),
                  ]),
                  _section('BANTUAN', [
                    (Icons.help_outline, 'FAQ', () => Get.toNamed(Routes.faq)),
                    (Icons.rate_review_outlined, 'Kirim Masukan', null),
                    (Icons.headset_mic_outlined, 'Hubungi Kami', null),
                  ]),
                  _section('LEGAL', [
                    (Icons.policy_outlined, 'Kebijakan Privasi', null),
                  ]),
                  _section('AKUN', [(Icons.logout, 'Keluar', _auth.logout)]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Material(
    color: AppColors.white,
    elevation: 2,
    shadowColor: AppColors.shadow,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  Widget _summary() {
    return _card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            const AvatarPicker(),
            const SizedBox(height: 16),
            Obx(() {
              final user = _auth.user.value;
              return Column(
                children: [
                  Text(
                    user?.displayName ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(fontSize: 12, color: AppColors.hint),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<(IconData, String, VoidCallback?)> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        _card(
          child: Column(
            children: [
              for (final (i, (icon, label, onTap)) in items.indexed) ...[
                if (i > 0)
                  const Divider(height: 1, indent: 64, color: AppColors.tile),
                ListTile(
                  onTap: onTap,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.surface,
                    child: Icon(icon, size: 18, color: AppColors.primary),
                  ),
                  title: Text(label, style: const TextStyle(fontSize: 12)),
                  trailing: const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.hint,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
