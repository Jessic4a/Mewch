import 'package:flutter/material.dart';
import 'main.dart';
import 'Cart.dart';
import 'HomePage.dart';
import 'MenuPage.dart';
import 'CartPage.dart';
import 'ProfilePage.dart';

/// Kerangka utama: 4 tab + navigasi bawah
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  int _menuTab = 0; // 0 Makanan, 1 Minuman, 2 Bermain
  int _menuKey = 0;

  void _bukaMenu(int tab) => setState(() {
        _menuTab = tab;
        _menuKey++;
        _index = 1;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: [
              HomePage(onBukaMenu: _bukaMenu),
              MenuPage(
                key: ValueKey(_menuKey),
                initialTab: _menuTab,
                onKeranjang: () => setState(() => _index = 2),
              ),
              const CartPage(),
              const ProfilePage(),
            ],
          ),
          Positioned(left: 20, right: 20, bottom: 20, child: _nav()),
        ],
      ),
    );
  }

  Widget _nav() {
    final icons = [Icons.home_outlined, Icons.local_cafe_outlined, Icons.shopping_cart_outlined, Icons.person_outline];
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: AppColors.dark, borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < icons.length; i++)
            GestureDetector(
              onTap: () => setState(() => _index = i),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _index == i ? AppColors.brown : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: i == 2
                    ? ListenableBuilder(
                        listenable: Cart.i,
                        builder: (_, __) => Badge(
                          isLabelVisible: Cart.i.jumlah > 0,
                          label: Text('${Cart.i.jumlah}'),
                          backgroundColor: const Color(0xFFC9A27A),
                          textColor: AppColors.dark,
                          child: Icon(icons[i], color: Colors.white),
                        ),
                      )
                    : Icon(icons[i], color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}