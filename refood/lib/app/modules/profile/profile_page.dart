import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String? _validateName(String? value) =>
      (value ?? '').trim().length < 3 ? 'Minimal 3 karakter' : null;

  String? _validatePhone(String? value) =>
      RegExp(r'^\+?[0-9]{9,15}$').hasMatch((value ?? '').trim())
      ? null
      : 'Nomor telepon 9-15 digit angka';

  Future<void> _editProfile(
    BuildContext context,
    String currentName,
    String currentPhone,
  ) async {
    final controller = auth();
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: currentName);
    final phoneController = TextEditingController(text: currentPhone);
    final navigator = Navigator.of(context, rootNavigator: true);

    final dialog = DialogRoute<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: _validateName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor HP'),
                validator: _validatePhone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          Obx(
            () => FilledButton(
              onPressed: controller.profileUpdating.value
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      final updated = await controller.updateProfile(
                        name: nameController.text.trim(),
                        phone: phoneController.text.trim(),
                      );
                      if (updated && dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
              child: controller.profileUpdating.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ),
        ],
      ),
    );
    try {
      await navigator.push(dialog);
      await dialog.completed;
    } finally {
      nameController.dispose();
      phoneController.dispose();
    }
  }

  @override
  Widget build(BuildContext c) {
    final controller = auth();
    return Obx(() {
      final user = controller.user.value;
      if (user == null) return const SizedBox.shrink();
      return Column(
        children: [
          header('Profil'),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(user.name),
                  subtitle: Text(user.role),
                ),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: Text(user.email),
                ),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: Text(user.phone),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _editProfile(c, user.name, user.phone),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profil'),
                ),
                OutlinedButton.icon(
                  onPressed: controller.logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
