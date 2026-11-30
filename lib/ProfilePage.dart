import 'package:flutter/material.dart';
import 'main.dart';
import 'Cart.dart';
import 'LoginPage.dart';
import 'widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          const HeaderBar(title: 'Profil'),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.chip,
                  child: Icon(Icons.person, size: 48, color: AppColors.brown),
                ),
                const SizedBox(height: 14),
                Text(Session.nama,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.dark)),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Cart.i.kosongkan();
                      Session.userId = null;
                      Session.nama = '';
                      Navigator.pushAndRemoveUntil(
                          context, MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brown,
                      side: const BorderSide(color: AppColors.brown, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}