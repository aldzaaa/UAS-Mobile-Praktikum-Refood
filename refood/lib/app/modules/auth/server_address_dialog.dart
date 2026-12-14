import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/ui_utils.dart';

class ServerAddressDialog extends StatefulWidget {
  const ServerAddressDialog(this.client, {super.key});

  final ApiClient client;

  @override
  State<ServerAddressDialog> createState() => _ServerAddressDialogState();
}

class _ServerAddressDialogState extends State<ServerAddressDialog> {
  final _form = GlobalKey<FormState>();
  late String _address = widget.client.baseUrl;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.client.setServerAddress(_address);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Alamat server'),
      scrollable: true,
      content: Form(
        key: _form,
        child: TextFormField(
          initialValue: _address,
          enabled: !_saving,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'URL API ReFood',
            helperText: 'Contoh http://192.168.1.10:8000/api',
            helperMaxLines: 2,
            errorText: _error,
            errorMaxLines: 2,
          ),
          onChanged: (value) => _address = value,
          validator: (value) =>
              ApiClient.normalizeServerAddress(value ?? '') == null
              ? 'Masukkan alamat HTTP atau HTTPS yang valid.'
              : null,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
