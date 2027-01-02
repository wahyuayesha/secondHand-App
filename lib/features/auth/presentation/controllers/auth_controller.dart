import 'package:get/get.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_session.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/register.dart';
import '../../domain/usecases/update_profile.dart';

enum AuthStatus { checking, authenticated, unauthenticated, offline }

class AuthController extends GetxController {
  AuthController(
    this._login,
    this._register,
    this._getSession,
    this._logout,
    this._updateProfile,
  );

  final Login _login;
  final Register _register;
  final GetSession _getSession;
  final Logout _logout;
  final UpdateProfile _updateProfile;

  final status = AuthStatus.checking.obs;
  final user = Rxn<User>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onReady() {
    super.onReady();
    checkSession();
  }

  Future<void> checkSession() async {
    status.value = AuthStatus.checking;
    final result = await _getSession(const NoParams());
    result.fold((failure) {
      errorMessage.value = failure.message;
      status.value = failure is UnauthorizedFailure
          ? AuthStatus.unauthenticated
          : AuthStatus.offline;
    }, _setUser);
  }

  Future<void> login(String email, String password) =>
      _submit(() => _login(LoginParams(email.trim(), password)));

  Future<void> register(String email, String password, String name) => _submit(
    () => _register(RegisterParams(email.trim(), password, name.trim())),
  );

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> updateProfile({String? displayName, String? email}) async {
    final result = await _updateProfile(
      UpdateProfileParams(displayName: displayName, email: email),
    );
    return result.fold((failure) => failure.message, (value) {
      user.value = value;
      return null;
    });
  }

  Future<void> logout() async {
    await _logout(const NoParams());
    _setUser(null);
  }

  /// Dipanggil interceptor saat refresh token sudah tidak berlaku.
  void sessionExpired() => _setUser(null);

  Future<void> _submit(Future<dynamic> Function() action) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    final result = await action();
    result.fold(
      (Failure failure) => errorMessage.value = failure.message,
      (User value) => _setUser(value),
    );
    isLoading.value = false;
  }

  void _setUser(User? value) {
    user.value = value;
    status.value = value == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;
  }
}
