import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../routes/app_routes.dart';
import '../../shared/refood_logo.dart';
import 'auth_controller.dart';
import 'server_address_dialog.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final obscure = true.obs;

  AuthController get auth => Get.find<AuthController>();

  String? validateEmail(String? v) =>
      GetUtils.isEmail((v ?? '').trim()) ? null : 'Email tidak valid';
  String? validatePassword(String? v) =>
      (v ?? '').length < 8 ? 'Minimal 8 karakter' : null;

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!formKey.currentState!.validate()) return;
    await auth.login(emailC.text.trim(), passC.text);
  }

  void goRegister() {
    auth.error.value = '';
    Get.toNamed(AppRoutes.register);
  }

  @override
  void onClose() {
    emailC.dispose();
    passC.dispose();
    super.onClose();
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.red.shade50,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(message, style: TextStyle(color: Colors.red.shade700)),
        ),
      ],
    ),
  );
}

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final a = c.auth;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: c.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: ReFoodLogo(size: 60),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Masuk ke ReFood',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Temukan makanan surplus dengan harga lebih terjangkau.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: c.emailC,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: c.validateEmail,
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => TextFormField(
                      controller: c.passC,
                      obscureText: c.obscure.value,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => c.submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            c.obscure.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => c.obscure.toggle(),
                        ),
                      ),
                      validator: c.validatePassword,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => a.error.value.isEmpty
                        ? const SizedBox.shrink()
                        : ErrorBanner(a.error.value),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => FilledButton(
                      onPressed: a.loading.value ? null : c.submit,
                      child: a.loading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Login'),
                    ),
                  ),
                  TextButton(
                    onPressed: c.goRegister,
                    child: const Text('Belum punya akun? Daftar'),
                  ),
                  if (ApiClient.canChangeServer)
                    Obx(
                      () => TextButton(
                        onPressed: a.loading.value
                            ? null
                            : () async {
                                final updated = await showDialog<bool>(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => ServerAddressDialog(
                                    Get.find<ApiClient>(),
                                  ),
                                );
                                if (updated == true) a.error.value = '';
                              },
                        child: const Text('Alamat server'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
