import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import 'auth_controller.dart';
import 'login_page.dart' show ErrorBanner;

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final phoneC = TextEditingController();
  final passC = TextEditingController();
  final role = UserModel.roleCustomer.obs;
  final obscure = true.obs;

  AuthController get auth => Get.find<AuthController>();

  String? validateName(String? v) => (v ?? '').trim().length < 3 ? 'Minimal 3 karakter' : null;
  String? validateEmail(String? v) => GetUtils.isEmail((v ?? '').trim()) ? null : 'Email tidak valid';
  String? validatePhone(String? v) =>
      RegExp(r'^\+?[0-9]{9,15}$').hasMatch((v ?? '').trim()) ? null : 'Nomor telepon 9-15 digit angka';
  String? validatePassword(String? v) => (v ?? '').length < 8 ? 'Minimal 8 karakter' : null;

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!formKey.currentState!.validate()) return;
    await auth.register(nameC.text.trim(), emailC.text.trim(), phoneC.text.trim(), passC.text, role.value);
  }

  @override
  void onClose() {
    nameC.dispose();
    emailC.dispose();
    phoneC.dispose();
    passC.dispose();
    super.onClose();
  }
}

class RegisterPage extends GetView<RegisterController> {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final a = c.auth;
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Akun')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: c.formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(
                  controller: c.nameC,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama'),
                  validator: c.validateName,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: c.emailC,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: c.validateEmail,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: c.phoneC,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Nomor Telepon'),
                  validator: c.validatePhone,
                ),
                const SizedBox(height: 12),
                Obx(() => TextFormField(
                      controller: c.passC,
                      obscureText: c.obscure.value,
                      decoration: InputDecoration(
                        labelText: 'Password (min. 8)',
                        suffixIcon: IconButton(
                          icon: Icon(c.obscure.value ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => c.obscure.toggle(),
                        ),
                      ),
                      validator: c.validatePassword,
                    )),
                const SizedBox(height: 16),
                Obx(() => SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: UserModel.roleCustomer, label: Text('Customer')),
                        ButtonSegment(value: UserModel.roleSeller, label: Text('Seller')),
                      ],
                      selected: {c.role.value},
                      onSelectionChanged: (s) => c.role.value = s.first,
                    )),
                const SizedBox(height: 12),
                Obx(() => a.error.value.isEmpty ? const SizedBox.shrink() : ErrorBanner(a.error.value)),
                const SizedBox(height: 12),
                Obx(() => FilledButton(
                      onPressed: a.loading.value ? null : c.submit,
                      child: a.loading.value
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Register'),
                    )),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
