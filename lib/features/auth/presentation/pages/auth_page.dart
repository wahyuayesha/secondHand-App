import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../app/routes/app_pages.dart';
import '../../../../core/constants/app_colors.dart';
import '../controllers/auth_controller.dart';

/// Halaman masuk dan daftar.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  bool _hidePassword = true;

  final _auth = Get.find<AuthController>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final Worker _worker;
  String? _inputError;

  @override
  void initState() {
    super.initState();
    _auth.errorMessage.value = null;
    _worker = ever(_auth.status, (status) {
      if (status == AuthStatus.authenticated) {
        // Mode daftar = pengguna baru, tampilkan onboarding dulu
        Get.offAllNamed(_isLogin ? Routes.home : Routes.onboarding);
      }
    });
  }

  @override
  void dispose() {
    _worker.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validate() {
    final email = _email.text.trim();
    if (!_isLogin && _name.text.trim().isEmpty) return 'Nama wajib diisi';
    if (!GetUtils.isEmail(email)) return 'Format email belum benar';
    if (_password.text.isEmpty) return 'Password wajib diisi';
    if (!_isLogin && _password.text.length < 8) {
      return 'Password minimal 8 karakter';
    }
    if (!_isLogin && _confirm.text != _password.text) {
      return 'Konfirmasi password tidak sama';
    }
    return null;
  }

  void _submit() {
    if (_auth.isLoading.value) return;
    FocusScope.of(context).unfocus();
    _auth.errorMessage.value = null;
    setState(() => _inputError = _validate());
    if (_inputError != null) return;

    if (_isLogin) {
      _auth.login(_email.text, _password.text);
    } else {
      _auth.register(_email.text, _password.text, _name.text);
    }
  }

  void _toggle() {
    if (_auth.isLoading.value) return;
    FocusScope.of(context).unfocus();
    _auth.errorMessage.value = null;
    _password.clear();
    _confirm.clear();
    setState(() {
      _isLogin = !_isLogin;
      _hidePassword = true;
      _inputError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    SizedBox(height: height * 0.39, child: _header()),
                    Expanded(child: _form()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Isi lama memudar dulu, baru isi baru muncul sambil naik sedikit.
  Widget _animated(Widget child) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: const Interval(0.4, 1, curve: Curves.easeOut),
      switchOutCurve: const Interval(0.4, 1, curve: Curves.easeIn),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.passthrough, children: [...previous, ?current]),
      child: child,
    );
  }

  Widget _header() {
    const subtitle = TextStyle(color: AppColors.white, fontSize: 13);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: _animated(
        Column(
          key: ValueKey(_isLogin),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isLogin ? 'Selamat Datang\nKembali!' : 'Daftarkan Dirimu',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 28,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            if (_isLogin)
              const Text.rich(
                TextSpan(
                  text: 'Ayo lanjut memberi barang kesempatan\nkedua ',
                  children: [
                    TextSpan(
                      text: 'dengan bantuan Agen AI',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: subtitle,
              )
            else
              const Text(
                'Siap merasakan mudahnya memberikan barang kesempatan kedua?',
                textAlign: TextAlign.center,
                style: subtitle,
              ),
          ],
        ),
      ),
    );
  }

  Widget _form() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      child: SafeArea(
        top: false,
        child: _animated(
          Column(
            key: ValueKey(_isLogin),
            children: [
              if (!_isLogin) ...[
                _field('name', 'Buat nama pengguna', _name),
                const SizedBox(height: 16),
              ],
              _field(
                'email',
                'Masukkan email',
                _email,
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              _field(
                'password',
                _isLogin ? 'Masukkan Password' : 'Buat Password',
                _password,
                obscure: true,
                last: _isLogin,
              ),
              if (!_isLogin) ...[
                const SizedBox(height: 16),
                _field(
                  'confirm',
                  'Konfirmasi Password',
                  _confirm,
                  obscure: true,
                ),
              ],
              if (_isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Get.snackbar(
                      'Lupa Password',
                      'Fitur ini belum tersedia',
                    ),
                    child: const Text(
                      'Lupa Password?',
                      style: TextStyle(color: AppColors.primary, fontSize: 12),
                    ),
                  ),
                ),
              SizedBox(height: _isLogin ? 4 : 12),
              Obx(() {
                final message = _inputError ?? _auth.errorMessage.value;
                return SizedBox(
                  height: 36,
                  child: Center(
                    child: Text(
                      message ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }),
              _button(_isLogin ? 'Masuk' : 'Daftar'),
              const Spacer(),
              const SizedBox(height: 24),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String id,
    String hint,
    TextEditingController controller, {
    bool obscure = false,
    bool last = true,
    TextInputType? keyboard,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return TextField(
      // key per mode, supaya isian tidak tertukar saat ganti mode
      key: ValueKey('$_isLogin-$id'),
      controller: controller,
      obscureText: obscure && _hidePassword,
      textInputAction: obscure && last
          ? TextInputAction.done
          : TextInputAction.next,
      onSubmitted: obscure && last ? (_) => _submit() : null,
      keyboardType: keyboard,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary),
        suffixIcon: obscure
            ? Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: _hidePassword
                      ? 'Tampilkan password'
                      : 'Sembunyikan password',
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.hint,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
              )
            : null,
      ),
    );
  }

  Widget _button(String label) {
    final radius = BorderRadius.circular(25);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      // Material sendiri agar gradasi Ink tidak tertutup latar putih
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          height: 50,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: AppGradients.button,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: _submit,
            child: Center(
              child: Obx(
                () => _auth.isLoading.value
                    ? LoadingAnimationWidget.staggeredDotsWave(
                        color: AppColors.white,
                        size: 28,
                      )
                    : Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          _isLogin ? "Belum Pernah Daftar? " : 'Sudah Pernah Daftar? ',
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        ),
        GestureDetector(
          onTap: _toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _isLogin ? 'Daftar' : 'Masuk',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
