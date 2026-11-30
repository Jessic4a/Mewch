import 'package:flutter/material.dart';
import 'main.dart';
import 'ApiService.dart';
import 'Cart.dart';
import 'MainShell.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      _pesan('Email dan kata sandi wajib diisi');
      return;
    }
    setState(() => _loading = true);
    final hasil = await ApiService.login(_email.text.trim(), _pass.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (hasil['success'] == true) {
      Session.userId = int.parse(hasil['data']['id'].toString());
      Session.nama = hasil['data']['nama'];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    } else {
      _pesan(hasil['message'] ?? 'Login gagal');
    }
  }

  void _pesan(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/logo.png', width: 200,
                        errorBuilder: (_, __, ___) => const Text('Mewch.',
                            style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold))),
                    const SizedBox(height: 12),
                    const Text('Ngopi dan makan bareng kucing lucu',
                        style: TextStyle(color: AppColors.chip, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
              decoration: const BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.only(topRight: Radius.circular(60)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Selamat datang kembali',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.dark)),
                    const SizedBox(height: 16),
                    _label('Email'),
                    _field(_email, 'nama@email.com', type: TextInputType.emailAddress),
                    const SizedBox(height: 14),
                    _label('Kata sandi'),
                    _field(_pass, 'Masukkan kata sandi', obscure: true),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text('Lupa kata sandi?',
                          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.brown, fontSize: 13)),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _masuk,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brown,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _loading
                            ? const SizedBox(width: 22, height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const RegisterPage())),
                        child: const Text('Belum punya akun? Daftar',
                            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.brown)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dark, fontSize: 13)),
      );

  Widget _field(TextEditingController c, String hint,
      {bool obscure = false, TextInputType? type}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border, width: 2),
    );
    return TextField(
      controller: c,
      obscureText: obscure,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.dark),
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.brown, width: 2)),
      ),
    );
  }
}