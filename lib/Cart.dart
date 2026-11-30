import 'package:flutter/material.dart';

/// Data login yang dipakai di seluruh aplikasi
class Session {
  static int? userId;
  static String nama = '';
}

class CartItem {
  final String tipe; // 'menu' | 'paket'
  final int id;
  final String nama;
  final int harga;
  int qty;
  CartItem({required this.tipe, required this.id, required this.nama, required this.harga, this.qty = 1});
  int get subtotal => harga * qty;
}

/// Keranjang belanja (singleton) - semua halaman membaca dari sini
class Cart extends ChangeNotifier {
  Cart._();
  static final Cart i = Cart._();

  final List<CartItem> items = [];
  int get jumlah => items.fold(0, (s, e) => s + e.qty);
  int get total => items.fold(0, (s, e) => s + e.subtotal);

  void tambah(String tipe, int id, String nama, int harga) {
    final ada = items.where((e) => e.tipe == tipe && e.id == id);
    if (ada.isNotEmpty) {
      ada.first.qty++;
    } else {
      items.add(CartItem(tipe: tipe, id: id, nama: nama, harga: harga));
    }
    notifyListeners();
  }

  void ubahQty(CartItem it, int delta) {
    it.qty += delta;
    if (it.qty <= 0) items.remove(it);
    notifyListeners();
  }

  void kosongkan() {
    items.clear();
    notifyListeners();
  }
}

void toast(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(teks),
      duration: const Duration(milliseconds: 900),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
    ));
}