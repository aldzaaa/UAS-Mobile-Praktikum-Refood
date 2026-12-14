import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/food_model.dart';
import '../../shared/widgets.dart';
import '../category/category_controller.dart';
import '../food/food_controller.dart';
import '../order/order_controller.dart';
import '../order/orders_page.dart';
import '../profile/profile_page.dart';

// ---------- Customer ----------
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});
  @override
  State<CustomerShell> createState() => _CShellState();
}

class _CShellState extends State<CustomerShell> {
  int i = 0;
  @override
  void initState() {
    super.initState();
    Get.find<CategoryController>().fetch();
    Get.find<FoodController>().fetch();
    Get.find<OrderController>().fetch();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: [HomePage(), const OrdersPage(seller: false), const ProfilePage()][i],
    bottomNavigationBar: NavigationBar(
      selectedIndex: i,
      onDestinationSelected: (v) {
        setState(() => i = v);
        if (v == 0) Get.find<FoodController>().fetch();
        if (v == 1) Get.find<OrderController>().fetch();
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Pesanan',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    ),
  );
}

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final fc = Get.find<FoodController>();
  final cc = Get.find<CategoryController>();
  @override
  Widget build(BuildContext c) => Column(
    children: [
      header(
        'Halo, ${auth().user.value?.name ?? ''}',
        'Makanan surplus di sekitarmu',
        Column(
          children: [
            TextField(
              onChanged: fc.search,
              decoration: const InputDecoration(
                hintText: 'Cari makanan...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final k in ['Semua', ...cc.names])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(k),
                          selected: fc.cat.value == k,
                          onSelected: (_) => fc.setCat(k),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: Obx(
          () => stateView(
            fc.loading,
            fc.error,
            fc.foods.length,
            fc.fetch,
            () => RefreshIndicator(
              onRefresh: fc.fetch,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final f in fc.foods)
                    FoodCard(f, onTap: () => Get.to(() => FoodDetailPage(f))),
                ],
              ),
            ),
            'Makanan tidak ditemukan',
          ),
        ),
      ),
    ],
  );
}

class FoodDetailPage extends StatelessWidget {
  final FoodModel f;
  const FoodDetailPage(this.f, {super.key});
  Widget row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(l, style: const TextStyle(color: Colors.black54)),
        ),
        Expanded(child: Text(v)),
      ],
    ),
  );
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text(f.name)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: thumb(f.emoji, s: 140, image: f.imageUrl)),
        const SizedBox(height: 16),
        Text(
          f.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text('${f.sellerName} · ${f.category}'),
        Row(
          children: [
            Text(
              rp(f.normalPrice),
              style: const TextStyle(
                decoration: TextDecoration.lineThrough,
                color: Colors.black45,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              rp(f.discountPrice),
              style: const TextStyle(
                fontSize: 26,
                color: green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Chip(label: Text('-${f.discountPercent}%')),
          ],
        ),
        Text('Stok tersisa: ${f.stock}'),
        const SizedBox(height: 12),
        const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
        Text(f.description),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFFE8F1E0),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                row('Lokasi', f.location),
                row('Waktu ambil', '${f.pickupStart} – ${f.pickupEnd}'),
                row('Alergen/simpan', f.allergen.isEmpty ? '-' : f.allergen),
              ],
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: Padding(
      padding: const EdgeInsets.all(16),
      child: FilledButton(
        onPressed: f.stock > 0 ? () => Get.to(() => CheckoutPage(f)) : null,
        child: const Text('Pesan Sekarang'),
      ),
    ),
  );
}

class CheckoutPage extends StatelessWidget {
  final FoodModel f;
  CheckoutPage(this.f, {super.key});
  final qty = 1.obs;
  final busy = false.obs;
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Pemesanan')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FoodCard(f),
        Card(
          color: Colors.white,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Obx(
              () => Row(
                children: [
                  const Text('Jumlah'),
                  const Spacer(),
                  IconButton(
                    onPressed: qty.value > 1 ? () => qty.value-- : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${qty.value}', style: const TextStyle(fontSize: 18)),
                  IconButton(
                    onPressed: qty.value < f.stock ? () => qty.value++ : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
        ),
        Card(
          color: Colors.white,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Obx(
              () => Column(
                children: [
                  Row(
                    children: [
                      const Text('Harga satuan'),
                      const Spacer(),
                      Text(rp(f.discountPrice)),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('Jumlah'),
                      const Spacer(),
                      Text('${qty.value}'),
                    ],
                  ),
                  const Divider(),
                  Row(
                    children: [
                      const Text('Total'),
                      const Spacer(),
                      Text(
                        rp(f.discountPrice * qty.value),
                        style: const TextStyle(
                          fontSize: 20,
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Card(
          color: const Color(0xFFFFE9DA),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Pembayaran saat pengambilan. Bayar langsung ke penjual. Ambil hari ini ${f.pickupStart} – ${f.pickupEnd}.',
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: Padding(
      padding: const EdgeInsets.all(16),
      child: Obx(
        () => FilledButton(
          onPressed: busy.value
              ? null
              : () async {
                  busy.value = true;
                  final ok = await Get.find<OrderController>().create(
                    f,
                    qty.value,
                  );
                  busy.value = false;
                  if (ok && c.mounted) Get.until((r) => r.isFirst);
                },
          child: busy.value
              ? const CircularProgressIndicator()
              : const Text('Konfirmasi Pesanan'),
        ),
      ),
    ),
  );
}
