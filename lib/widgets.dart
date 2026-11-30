import 'package:flutter/material.dart';
import 'main.dart';
import 'Cart.dart';
import 'ApiService.dart';

/// Header cokelat tua yang dipakai halaman Menu, Keranjang, Checkout, Profil
class HeaderBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onCart;
  final Widget? bottom;
  const HeaderBar({super.key, required this.title, this.onBack, this.onCart, this.bottom});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 44,
                child: onBack == null
                    ? null
                    : GestureDetector(
                        onTap: onBack,
                        child: _bulat(const Icon(Icons.chevron_left, color: AppColors.dark)),
                      ),
              ),
              Expanded(
                child: Center(
                  child: Text(title,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                ),
              ),
              SizedBox(
                width: 44,
                child: onCart == null
                    ? null
                    : ListenableBuilder(
                        listenable: Cart.i,
                        builder: (_, __) => GestureDetector(
                          onTap: onCart,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _bulat(const Icon(Icons.shopping_cart_outlined, color: AppColors.dark)),
                              if (Cart.i.jumlah > 0)
                                Positioned(
                                  right: -2,
                                  top: -4,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration:
                                        const BoxDecoration(color: Color(0xFFC9A27A), shape: BoxShape.circle),
                                    child: Text('${Cart.i.jumlah}',
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
          if (bottom != null) ...[const SizedBox(height: 14), bottom!],
        ],
      ),
    );
  }

  Widget _bulat(Widget icon) => Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: AppColors.cream, shape: BoxShape.circle),
        child: icon,
      );
}

/// Gambar menu dari server, dengan ikon pengganti kalau belum ada
class GambarMenu extends StatelessWidget {
  final String? gambar;
  final double size;
  const GambarMenu({super.key, required this.gambar, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final pengganti = Container(
      color: AppColors.chip,
      child: const Icon(Icons.restaurant, color: AppColors.brown),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: size,
        height: size,
        child: (gambar == null || gambar!.isEmpty)
            ? pengganti
            : Image.network('${ApiService.imageUrl}/$gambar',
                fit: BoxFit.cover, errorBuilder: (_, __, ___) => pengganti),
      ),
    );
  }
}

class JudulSeksi extends StatelessWidget {
  final String teks;
  const JudulSeksi(this.teks, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 6),
        child: Row(
          children: [
            const Icon(Icons.circle, size: 7, color: AppColors.dark),
            const SizedBox(width: 8),
            Text(teks,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.dark)),
          ],
        ),
      );
}