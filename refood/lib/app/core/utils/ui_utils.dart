import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pesan error yang aman ditampilkan ke user (ApiException.toString() sudah berupa pesan bersih).
String errorMessage(Object e) => e.toString().replaceFirst('Exception: ', '');

void toast(String m, {bool err = false}) => Get.snackbar(err ? 'Gagal' : 'Berhasil', m,
    backgroundColor: err ? Colors.red.shade100 : Colors.green.shade100, margin: const EdgeInsets.all(12));
