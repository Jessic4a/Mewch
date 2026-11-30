import 'package:flutter/material.dart';
import 'main.dart';
import 'ApiService.dart';
import 'Cart.dart';

class HomePage extends StatefulWidget {
  final void Function(int tab) onBukaMenu; // 0 Makanan, 1 Minuman, 2 Bermain
  const HomePage({super.key, required this.onBukaMenu});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _cari = TextEditingController();
  List<MenuItem> _menu = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatMenu();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Tanpa kata kunci -> Menu Favorit | dengan kata kunci -> hasil pencarian
  Future<void> _muatMenu() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final q = _cari.text.trim();
      final data = await ApiService.getMenu(favorit: q.isEmpty, q: q);
      if (!mounted) return;
      setState(() => _menu = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memuat menu. Cek koneksi server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mencari = _cari.text.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _muatMenu,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListenableBuilder(listenable: Cart.i, builder: (_, __) => _header()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        _banner(),
                        const SizedBox(height: 16),
                        _kategori(),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(mencari ? 'Hasil pencarian' : 'Menu Favorit',
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.dark)),
                            const Text('Lihat semua',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, color: AppColors.brown, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _isiMenu(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiMenu() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator(color: AppColors.brown)),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Column(
            children: [
              Text(_error!, style: const TextStyle(color: AppColors.dark)),
              TextButton(onPressed: _muatMenu, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }
    if (_menu.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 30),
        child: Center(child: Text('Menu tidak ditemukan')),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _menu.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (_, i) => _kartuMenu(_menu[i]),
    );
  }

  Widget _header() => Container(
        padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
        decoration: const BoxDecoration(
          color: AppColors.dark,
          borderRadius: BorderRadius.only(bottomRight: Radius.circular(40), bottomLeft: Radius.circular(40)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Selamat datang di', style: TextStyle(color: AppColors.chip, fontSize: 13)),
                    Text('Mewch Cafe',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  ],
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.cream,
                      child: Icon(Icons.shopping_cart_outlined, color: AppColors.dark),
                    ),
                    if (Cart.i.jumlah > 0)
                      Positioned(
                        right: -2,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(color: Color(0xFFC9A27A), shape: BoxShape.circle),
                          child: Text('${Cart.i.jumlah}',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _cari,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _muatMenu(),
              decoration: InputDecoration(
                hintText: 'Cari menu favoritmu',
                hintStyle: const TextStyle(color: AppColors.dark),
                prefixIcon: const Icon(Icons.search, color: AppColors.dark),
                filled: true,
                fillColor: AppColors.cream,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      );

  Widget _banner() => Container(
        height: 175,
        padding: const EdgeInsets.only(left: 18),
        decoration: BoxDecoration(color: AppColors.brown, borderRadius: BorderRadius.circular(22)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Paket bermain',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Main bareng\nkucing',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, height: 1.15)),
                  const SizedBox(height: 4),
                  const Text('Pilih 1 jam atau sepuasnya.',
                      style: TextStyle(color: Colors.white, fontSize: 11)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => widget.onBukaMenu(2),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.cream,
                      foregroundColor: AppColors.dark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Pesan Sekarang', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(22), bottomRight: Radius.circular(22)),
                child: Image.asset('assets/images/kucing.png', fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 80, color: Colors.white54)),
              ),
            ),
          ],
        ),
      );

  Widget _kategori() {
    final data = [
      {'nama': 'Makanan', 'icon': Icons.ramen_dining},
      {'nama': 'Minuman', 'icon': Icons.local_cafe_outlined},
      {'nama': 'Bermain', 'icon': Icons.pets},
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (var i = 0; i < data.length; i++)
          GestureDetector(
            onTap: () => widget.onBukaMenu(i),
            child: Column(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1DFC5),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(data[i]['icon'] as IconData, color: AppColors.dark),
                ),
                const SizedBox(height: 6),
                Text(data[i]['nama'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.dark)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _kartuMenu(MenuItem m) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: double.infinity,
                  child: m.gambar == null || m.gambar!.isEmpty
                      ? Container(
                          color: AppColors.chip,
                          child: const Icon(Icons.restaurant, color: AppColors.brown, size: 32))
                      : Image.network('${ApiService.imageUrl}/${m.gambar}',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              color: AppColors.chip,
                              child: const Icon(Icons.restaurant, color: AppColors.brown, size: 32))),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(m.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.dark)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(m.hargaRupiah,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.brown)),
                GestureDetector(
                  onTap: () {
                    Cart.i.tambah('menu', m.id, m.nama, m.harga);
                    toast(context, '${m.nama} ditambahkan');
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(color: AppColors.brown, shape: BoxShape.circle),
                    child: const Icon(Icons.add, color: Colors.white, size: 26),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}