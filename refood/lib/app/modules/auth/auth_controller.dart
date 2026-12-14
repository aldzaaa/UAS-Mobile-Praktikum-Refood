import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../../core/utils/ui_utils.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../food/food_controller.dart';
import '../order/order_controller.dart';

class AuthController extends GetxController {
  AuthController(this._service, this._tokens);

  final AuthService _service;
  final TokenStorage _tokens;

  final user = Rxn<UserModel>();
  final loading = false.obs;
  final profileUpdating = false.obs;
  final error = ''.obs;

  /// Dipanggil Splash: kalau ada token tersimpan, validasi ke GET /api/user lalu masuk ke halaman sesuai role.
  Future<void> bootstrap() async {
    if (!_tokens.hasToken) return _goLogin();
    try {
      user.value = await _service.me();
      _goHome();
    } on ApiException catch (e) {
      // 401 -> token sudah dihapus interceptor. Error jaringan -> token dipertahankan.
      error.value = e.statusCode == 401 ? '' : e.message;
      _goLogin();
    } catch (_) {
      _goLogin();
    }
  }

  Future<void> login(String email, String password) =>
      _authenticate(() => _service.login(email, password));

  Future<void> register(
    String name,
    String email,
    String phone,
    String password,
    String role,
  ) => _authenticate(
    () => _service.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      role: role,
    ),
  );

  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    if (profileUpdating.value) return false;
    profileUpdating.value = true;
    try {
      user.value = await _service.updateProfile(name: name, phone: phone);
      toast('Profil berhasil diperbarui');
      return true;
    } catch (e) {
      toast(errorMessage(e), err: true);
      return false;
    } finally {
      profileUpdating.value = false;
    }
  }

  Future<void> _authenticate(Future<AuthResult> Function() call) async {
    if (loading.value) return;
    loading.value = true;
    error.value = '';
    try {
      final result = await call();
      await _tokens.save(result.token);
      user.value = result.user;
      _goHome();
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Terjadi kesalahan tidak terduga. Coba lagi.';
    } finally {
      loading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _service.logout();
    } catch (_) {
      // Tetap logout lokal walau server tidak terjangkau.
    }
    await _tokens.clear();
    _resetSession();
    _goLogin();
  }

  /// Token ditolak server (kedaluwarsa/dicabut) saat user sedang memakai app.
  void handleUnauthorized() {
    if (user.value == null) return;
    _resetSession();
    error.value = 'Sesi berakhir. Silakan login kembali.';
    _goLogin();
  }

  void _resetSession() {
    user.value = null;
    error.value = '';
    Get.find<FoodController>().reset();
    Get.find<OrderController>().reset();
  }

  void _goLogin() => Get.offAllNamed(AppRoutes.login);

  void _goHome() => Get.offAllNamed(
    user.value!.isSeller ? AppRoutes.seller : AppRoutes.customer,
  );
}
