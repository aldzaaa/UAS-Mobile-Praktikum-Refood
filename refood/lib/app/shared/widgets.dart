import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/models/food_model.dart';
import '../modules/auth/auth_controller.dart';

const green = Color(0xFF1B7F5F);
final auth = Get.find<AuthController>;
String rp(int n) => 'Rp${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

Widget statusChip(String s) {
  final c = {'pending': Colors.orange, 'confirmed': Colors.blue, 'picked_up': green, 'cancelled': Colors.red}[s] ?? Colors.grey;
  return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: .15), borderRadius: BorderRadius.circular(8)),
      child: Text(s.replaceAll('_', ' '), style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)));
}

Widget thumb(String e, {double s = 64, String? image}) {
  if (image != null && image.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        image,
        width: s,
        height: s,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _emojiThumb(e, s),
      ),
    );
  }
  return _emojiThumb(e, s);
}

Widget _emojiThumb(String e, double s) => Container(
    width: s, height: s, alignment: Alignment.center,
    decoration: BoxDecoration(color: const Color(0xFFE3F1D6), borderRadius: BorderRadius.circular(12)),
    child: Text(e, style: TextStyle(fontSize: s * .5)));

Widget stateView(RxBool loading, RxString error, int count, VoidCallback retry, Widget Function() list, String empty) {
  if (loading.value && count == 0) return const Center(child: CircularProgressIndicator());
  if (error.value.isNotEmpty) {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(error.value, style: const TextStyle(color: Colors.red)),
      TextButton(onPressed: retry, child: const Text('Coba lagi'))]));
  }
  if (count == 0) return Center(child: Text(empty));
  return list();
}

Widget header(String t, [String? sub, Widget? child]) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
    decoration: const BoxDecoration(color: green, borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
      if (sub != null) Text(sub, style: const TextStyle(color: Colors.white70)),
      if (child != null) ...[const SizedBox(height: 12), child],
    ]));

class FoodCard extends StatelessWidget {
  final FoodModel f;
  final VoidCallback? onTap;
  final Widget? trailing;
  const FoodCard(this.f, {super.key, this.onTap, this.trailing});
  @override
  Widget build(BuildContext c) => Card(color: Colors.white, elevation: 0, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        Row(children: [
          thumb(f.emoji, image: f.imageUrl),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${f.sellerName} · ${f.category}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Row(children: [
              Text(rp(f.normalPrice), style: const TextStyle(decoration: TextDecoration.lineThrough, fontSize: 12, color: Colors.black45)),
              const SizedBox(width: 6),
              Text(rp(f.discountPrice), style: const TextStyle(color: green, fontWeight: FontWeight.bold, fontSize: 16))]),
            Text(f.stock > 0 ? 'Stok: ${f.stock}' : 'Habis', style: TextStyle(fontSize: 12, color: f.stock > 0 ? green : Colors.red)),
          ])),
        ]),
        if (trailing != null) trailing!,
      ]))));
}
