import 'package:flutter/material.dart';
import 'main.dart';
import 'ApiService.dart';
import 'Cart.dart';
import 'widgets.dart';

class MenuPage extends StatefulWidget {
  final int initialTab;
  final VoidCallback onKeranjang;
  const MenuPage({super.key, required this.initialTab, required this.onKeranjang});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late int _tab = widget.initialTab;
  static const _judul = ['Makanan', 'Minuman', 'Bermain'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          HeaderBar(
            title: 'Menu',
            onCart: widget.onKeranjang,
            bottom: Row(
              children: [
                for (var i = 0; i < _judul.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _tab == i ? AppColors.cream : const Color(0xFF5A3F37),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(_judul[i],
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: _tab == i ? AppColors.dark : Colors.white)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: const [
                DaftarMenu(kategori: 1),
                DaftarMenu(kategori: 2),
                BermainView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar menu per kategori, dikelompokkan per sub-kategori
class DaftarMenu extends StatefulWidget {
  final int kategori;
  const DaftarMenu({super.key, required this.kategori});
  @override
  State<DaftarMenu> createState() => _DaftarMenuState();
}

class _DaftarMenuState extends State<DaftarMenu> {
  late Future<List<MenuItem>> _f = ApiService.getMenu(kategori: widget.kategori);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MenuItem>>(
      future: _f,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.brown));
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Gagal memuat menu'),
                TextButton(
                  onPressed: () => setState(() => _f = ApiService.getMenu(kategori: widget.kategori)),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        final grup = <String, List<MenuItem>>{};
        for (final m in snap.data!) {
          grup.putIfAbsent(m.subKategori, () => []).add(m);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            for (final e in grup.entries) ...[
              if (e.key.isNotEmpty) JudulSeksi(e.key),
              for (final m in e.value) _baris(context, m),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }

  Widget _baris(BuildContext context, MenuItem m) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            GambarMenu(gambar: m.gambar, size: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.dark)),
                  if (m.deskripsi.isNotEmpty)
                    Text(m.deskripsi,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: AppColors.brown)),
                  const SizedBox(height: 4),
                  Text(m.hargaRupiah,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.brown)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                Cart.i.tambah('menu', m.id, m.nama, m.harga);
                toast(context, '${m.nama} ditambahkan');
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: AppColors.brown, shape: BoxShape.circle),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        ),
      );
}

/// Tab "Bermain": pilih paket, lihat kucing, tambah ke keranjang
class BermainView extends StatefulWidget {
  const BermainView({super.key});
  @override
  State<BermainView> createState() => _BermainViewState();
}

class _BermainViewState extends State<BermainView> {
  late Future<BermainData> _f = ApiService.getBermain();
  int? _pilih;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<BermainData>(
      future: _f,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.brown));
        }
        if (snap.hasError || snap.data!.paket.isEmpty) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _f = ApiService.getBermain()),
              child: const Text('Gagal memuat. Coba lagi'),
            ),
          );
        }

        final data = snap.data!;
        final dipilih = _pilih ?? data.paket.first.id;
        final paket = data.paket.firstWhere((p) => p.id == dipilih);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            const JudulSeksi('Pilih paket bermain'),
            for (final p in data.paket) _kartuPaket(p, p.id == dipilih),
            const SizedBox(height: 8),
            const JudulSeksi('Kenalan dengan kucing kami'),
            Row(
              children: [
                for (final k in data.kucing)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.chip,
                          backgroundImage:
                              (k.gambar == null || k.gambar!.isEmpty)
                                  ? null
                                  : NetworkImage('${ApiService.imageUrl}/${k.gambar}'),
                          child: (k.gambar == null || k.gambar!.isEmpty)
                              ? const Icon(Icons.pets, color: AppColors.brown)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(k.nama,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.dark)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const JudulSeksi('Aturan singkat'),
            const Text(
              'Cuci tangan sebelum bermain. Jangan mengganggu kucing yang sedang tidur atau makan. '
              'Ikuti arahan staf kami.',
              style: TextStyle(fontSize: 12, color: AppColors.brown, height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Cart.i.tambah('paket', paket.id, 'Bermain ${paket.nama}', paket.harga);
                  toast(context, 'Bermain ${paket.nama} ditambahkan');
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Tambah ke Keranjang',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _kartuPaket(PaketBermain p, bool aktif) => GestureDetector(
        onTap: () => setState(() => _pilih = p.id),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: aktif ? AppColors.brown : AppColors.border, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.nama,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.dark)),
                    const SizedBox(height: 2),
                    Text(p.deskripsi, style: const TextStyle(fontSize: 11, color: AppColors.brown)),
                    const SizedBox(height: 4),
                    Text(rupiah(p.harga),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.brown)),
                  ],
                ),
              ),
              Icon(aktif ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: AppColors.brown),
            ],
          ),
        ),
      );
}