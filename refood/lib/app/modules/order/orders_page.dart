import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/widgets.dart';
import 'order_controller.dart';

class OrdersPage extends StatelessWidget {
  final bool seller;
  const OrdersPage({super.key, required this.seller});
  @override
  Widget build(BuildContext c) {
    final oc = Get.find<OrderController>();
    final filter = 'Semua'.obs;
    return Column(
      children: [
        header(
          seller ? 'Pesanan Masuk' : 'Pesanan Saya',
          seller ? null : 'Pantau pesanan, siap diambil.',
        ),
        if (seller)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Obx(
              () => Wrap(
                spacing: 8,
                children: [
                  for (final k in [
                    'Semua',
                    'pending',
                    'confirmed',
                    'picked_up',
                    'cancelled',
                  ])
                    ChoiceChip(
                      label: Text(k),
                      selected: filter.value == k,
                      onSelected: (_) => filter.value = k,
                    ),
                ],
              ),
            ),
          ),
        Expanded(
          child: Obx(() {
            final list = oc.orders
                .where(
                  (o) => filter.value == 'Semua' || o.status == filter.value,
                )
                .toList();
            final updating = oc.updating.toSet();
            return stateView(
              oc.loading,
              oc.error,
              list.length,
              oc.fetch,
              () => RefreshIndicator(
                onRefresh: oc.fetch,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final o in list)
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      o.foodName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  statusChip(o.status),
                                ],
                              ),
                              Text(
                                '${seller ? 'Customer: ${o.customerName} · ' : ''}Jumlah: ${o.quantity} · Kode: ${o.code}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                'Total: ${rp(o.total)}',
                                style: const TextStyle(
                                  color: green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (seller && o.status == 'pending')
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: updating.contains(o.id)
                                            ? null
                                            : () =>
                                                  oc.setStatus(o, 'confirmed'),
                                        child: const Text('Konfirmasi'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: updating.contains(o.id)
                                            ? null
                                            : () =>
                                                  oc.setStatus(o, 'cancelled'),
                                        child: const Text('Tolak'),
                                      ),
                                    ),
                                  ],
                                ),
                              if (seller && o.status == 'confirmed')
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: updating.contains(o.id)
                                            ? null
                                            : () =>
                                                  oc.setStatus(o, 'picked_up'),
                                        child: const Text('Tandai Diambil'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: updating.contains(o.id)
                                            ? null
                                            : () =>
                                                  oc.setStatus(o, 'cancelled'),
                                        child: const Text('Batalkan'),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              'Belum ada pesanan',
            );
          }),
        ),
      ],
    );
  }
}
