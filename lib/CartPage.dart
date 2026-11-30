import 'package:flutter/material.dart';
import 'main.dart';
import 'ApiService.dart';
import 'Cart.dart';
import 'widgets.dart';
import 'CheckoutPage.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          const HeaderBar(title: 'Keranjang'),
          Expanded(
            child: ListenableBuilder(
              listenable: Cart.i,
              builder: (context, _) {
                if (Cart.i.items.isEmpty) {
                  return const Center(
                    child: Text('Keranjang masih kosong', style: TextStyle(color: AppColors.brown)),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                  children: [
                    for (final it in Cart.i.items) _baris(it),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.field, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: [
                          _ringkas('Subtotal', Cart.i.total, tebal: false),
                          const Divider(color: AppColors.border),
                          _ringkas('Total', Cart.i.total, tebal: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const CheckoutPage())),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brown,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Lanjut ke Checkout',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _baris(CartItem it) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(14)),
              child: Icon(it.tipe == 'paket' ? Icons.pets : Icons.restaurant, color: AppColors.brown),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(it.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.dark)),
                  const SizedBox(height: 4),
                  Text(rupiah(it.harga),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.brown)),
                ],
              ),
            ),
            _tombol(Icons.remove, () => Cart.i.ubahQty(it, -1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('${it.qty}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.dark)),
            ),
            _tombol(Icons.add, () => Cart.i.ubahQty(it, 1), isi: true),
          ],
        ),
      );

  Widget _tombol(IconData icon, VoidCallback onTap, {bool isi = false}) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isi ? AppColors.brown : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.brown, width: 1.5),
          ),
          child: Icon(icon, size: 16, color: isi ? Colors.white : AppColors.brown),
        ),
      );

  Widget _ringkas(String label, int nilai, {required bool tebal}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: tebal ? FontWeight.w800 : FontWeight.w500, color: AppColors.dark)),
          Text(rupiah(nilai),
              style: TextStyle(
                  fontWeight: tebal ? FontWeight.w800 : FontWeight.w600, color: AppColors.dark)),
        ],
      );
}