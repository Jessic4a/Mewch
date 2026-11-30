import 'package:flutter/material.dart';
import 'main.dart';
import 'ApiService.dart';
import 'Cart.dart';
import 'widgets.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final _nama = TextEditingController(text: Session.nama);
  final _meja = TextEditingController();
  String _metode = 'QRIS';
  bool _loading = false;

  static const _opsi = {
    'QRIS': 'QRIS',
    'TUNAI': 'Tunai di kasir',
    'TRANSFER': 'Transfer bank',
  };

  @override
  void dispose() {
    _nama.dispose();
    _meja.dispose();
    super.dispose();
  }

  Future<void> _bayar() async {
    if (_nama.text.trim().isEmpty || _meja.text.trim().isEmpty) {
      toast(context, 'Nama pemesan dan nomor meja wajib diisi');
      return;
    }
    setState(() => _loading = true);
    final total = Cart.i.total;
    final hasil = await ApiService.checkout(
      userId: Session.userId,
      nama: _nama.text.trim(),
      meja: _meja.text.trim(),
      metode: _metode,
      items: Cart.i.items.map((e) => {'tipe': e.tipe, 'id': e.id, 'qty': e.qty}).toList(),
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (hasil['success'] != true) {
      toast(context, hasil['message'] ?? 'Pesanan gagal');
      return;
    }

    final id = hasil['data']['pesanan_id'];
    Cart.i.kosongkan();
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('Pesanan berhasil'),
        content: Text('Nomor pesanan #$id\nTotal ${rupiah(total)}\nPembayaran: ${_opsi[_metode]}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          HeaderBar(title: 'Checkout', onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Nama pemesan'),
                  _field(_nama, 'Nama kamu'),
                  const SizedBox(height: 14),
                  _label('Nomor meja'),
                  _field(_meja, 'Contoh: 5', type: TextInputType.number),
                  const SizedBox(height: 18),
                  const JudulSeksi('Metode pembayaran'),
                  for (final e in _opsi.entries) _radio(e.key, e.value),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(color: AppColors.dark, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total bayar',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        Text(rupiah(Cart.i.total),
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _bayar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Bayar Sekarang',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _radio(String kode, String label) {
    final aktif = _metode == kode;
    return GestureDetector(
      onTap: () => setState(() => _metode = kode),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: aktif ? AppColors.brown : AppColors.border, width: 2),
        ),
        child: Row(
          children: [
            Icon(aktif ? Icons.radio_button_checked : Icons.radio_button_off, color: AppColors.brown),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.dark)),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dark, fontSize: 13)),
      );

  Widget _field(TextEditingController c, String hint, {TextInputType? type}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border, width: 2),
    );
    return TextField(
      controller: c,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.brown, width: 2)),
      ),
    );
  }
}