import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/food_model.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets.dart';
import '../category/category_controller.dart';
import '../food/food_controller.dart';
import '../order/order_controller.dart';
import '../order/orders_page.dart';
import '../profile/profile_page.dart';

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});
  @override
  State<SellerShell> createState() => _SShellState();
}

class _SShellState extends State<SellerShell> {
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
    body: [
      DashboardPage(),
      const OrdersPage(seller: true),
      const ProfilePage(),
    ][i],
    bottomNavigationBar: NavigationBar(
      selectedIndex: i,
      onDestinationSelected: (v) {
        setState(() => i = v);
        if (v == 1) Get.find<OrderController>().fetch();
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          label: 'Dashboard',
        ),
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

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});
  final fc = Get.find<FoodController>();
  final oc = Get.find<OrderController>();
  @override
  Widget build(BuildContext c) {
    final user = auth().user.value;
    if (user == null) return const SizedBox.shrink();
    final uid = user.id;
    return Column(
      children: [
        header(
          'Dashboard Seller',
          user.name,
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: Card(
                    child: ListTile(
                      title: Text(
                        '${fc.foods.where((f) => f.sellerId == uid).length}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text('Produk'),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    child: ListTile(
                      title: Text(
                        '${oc.orders.length}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text('Pesanan'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              const Text(
                'Produk Saya',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: () => Get.to(() => FoodFormPage()),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Produk'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            final mine = fc.foods.where((f) => f.sellerId == uid).toList();
            return stateView(
              fc.loading,
              fc.error,
              mine.length,
              fc.fetch,
              () => RefreshIndicator(
                onRefresh: fc.fetch,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final f in mine)
                      FoodCard(
                        f,
                        trailing: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  Get.to(() => FoodFormPage(food: f)),
                              child: const Text('Edit'),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Hapus'),
                              onPressed: () => Get.defaultDialog(
                                title: 'Hapus produk?',
                                middleText: f.name,
                                textConfirm: 'Hapus',
                                textCancel: 'Batal',
                                onConfirm: () {
                                  Get.back();
                                  fc.remove(f.id);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              'Belum ada produk',
            );
          }),
        ),
      ],
    );
  }
}

class FoodFormPage extends StatelessWidget {
  final FoodModel? food;
  FoodFormPage({super.key, this.food});
  final f = GlobalKey<FormState>();
  late final name = TextEditingController(text: food?.name);
  late final stock = TextEditingController(text: food?.stock.toString());
  late final normal = TextEditingController(text: food?.normalPrice.toString());
  late final disc = TextEditingController(text: food?.discountPrice.toString());
  late final loc = TextEditingController(
    text: food?.location ?? 'Jl. Contoh No. 1, Malang',
  );
  late final start = TextEditingController(text: food?.pickupStart ?? '16.00');
  late final end = TextEditingController(text: food?.pickupEnd ?? '20.00');
  late final allergen = TextEditingController(text: food?.allergen);
  late final desc = TextEditingController(text: food?.description);
  late final cat = (food?.category ?? 'Roti').obs;
  final busy = false.obs;
  final selectedImage = Rxn<XFile>();
  final selectedImageBytes = Rxn<Uint8List>();
  String? _req(String? v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null;
  String? _num(String? v) =>
      int.tryParse(v ?? '') == null ? 'Angka saja' : null;

  Widget _g(Widget a, [Widget? b]) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: b == null
        ? a
        : Row(
            children: [
              Expanded(child: a),
              const SizedBox(width: 12),
              Expanded(child: b),
            ],
          ),
  );

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (image == null) return;
      selectedImage.value = image;
      selectedImageBytes.value = await image.readAsBytes();
    } on PlatformException catch (error) {
      Get.snackbar('Gagal memilih foto', error.message ?? error.code);
    }
  }

  Future<void> _save() async {
    busy.value = true;
    final u = auth().user.value!;
    final ok = await Get.find<FoodController>().save(
      FoodModel(
        id: food?.id ?? 0,
        sellerId: u.id,
        sellerName: u.name,
        name: name.text.trim(),
        description: desc.text.trim(),
        category: cat.value,
        normalPrice: int.parse(normal.text),
        discountPrice: int.parse(disc.text),
        stock: int.parse(stock.text),
        location: loc.text.trim(),
        pickupStart: start.text.trim(),
        pickupEnd: end.text.trim(),
        allergen: allergen.text.trim(),
        emoji:
            food?.emoji ??
            {
              'Roti': '🍞',
              'Makanan Berat': '🍛',
              'Minuman': '🍹',
              'Camilan': '🍩',
            }[cat.value] ??
            '🍽️',
      ),
      image: selectedImage.value,
      previousStock: food?.stock,
    );
    busy.value = false;
    if (ok) Get.offAllNamed(AppRoutes.seller);
  }

  void _confirmSave() {
    if (!f.currentState!.validate()) return;
    final isEdit = food != null;
    Get.defaultDialog(
      title: isEdit ? 'Simpan perubahan produk?' : 'Tambah produk baru?',
      middleText:
          '${name.text.trim()} akan ${isEdit ? 'diperbarui' : 'ditambahkan'}.',
      textConfirm: 'Ya, Simpan',
      textCancel: 'Batal',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back();
        await _save();
      },
    );
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text(food == null ? 'Tambah Produk' : 'Edit Produk')),
    body: Form(
      key: f,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(() {
            final bytes = selectedImageBytes.value;
            final imageUrl = food?.imageUrl;
            return Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    color: const Color(0xFFE3F1D6),
                    alignment: Alignment.center,
                    child: bytes != null
                        ? Image.memory(
                            bytes,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : imageUrl != null
                        ? Image.network(
                            imageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.fastfood, size: 56),
                          )
                        : const Icon(Icons.fastfood, size: 56),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    selectedImage.value == null
                        ? 'Pilih Foto dari Galeri'
                        : 'Ganti Foto',
                  ),
                ),
              ],
            );
          }),
          _g(
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nama Makanan'),
              validator: _req,
            ),
          ),
          _g(
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: cat.value,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: Get.find<CategoryController>().names
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => cat.value = v!,
              ),
            ),
            TextFormField(
              controller: stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
              validator: _num,
            ),
          ),
          _g(
            TextFormField(
              controller: normal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga Normal'),
              validator: _num,
            ),
            TextFormField(
              controller: disc,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga Diskon'),
              validator: (v) =>
                  _num(v) ??
                  ((int.parse(v!) >= (int.tryParse(normal.text) ?? 1 << 30))
                      ? 'Harus < harga normal'
                      : null),
            ),
          ),
          _g(
            TextFormField(
              controller: loc,
              decoration: const InputDecoration(
                labelText: 'Lokasi Pengambilan',
              ),
              validator: _req,
            ),
          ),
          _g(
            TextFormField(
              controller: start,
              decoration: const InputDecoration(labelText: 'Mulai Ambil'),
              validator: _req,
            ),
            TextFormField(
              controller: end,
              decoration: const InputDecoration(labelText: 'Batas Ambil'),
              validator: _req,
            ),
          ),
          _g(
            TextFormField(
              controller: allergen,
              decoration: const InputDecoration(
                labelText: 'Alergen & Penyimpanan',
              ),
            ),
          ),
          _g(
            TextFormField(
              controller: desc,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: Padding(
      padding: const EdgeInsets.all(16),
      child: Obx(
        () => FilledButton(
          onPressed: busy.value
              ? null
              : () async {
                  _confirmSave();
                },
          child: busy.value
              ? const CircularProgressIndicator()
              : const Text('Simpan'),
        ),
      ),
    ),
  );
}
