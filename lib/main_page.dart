import 'package:flutter/material.dart';
import 'katalog_page.dart';
import 'admin_auth_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  bool _isLoggedIn = false; // Menyimpan status apakah Admin sudah login

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _setLoginStatus(bool status) {
    setState(() {
      _isLoggedIn = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Daftar halaman di Bottom Nav
    final List<Widget> pages = [
      const KatalogPage(), // Index 0: Halaman Pembeli
      // Index 1: Halaman Admin (Logika: Jika belum login arahkan ke Auth, jika sudah arahkan ke Dashboard)
      _isLoggedIn
          ? const Center(
              child: Text(
                'DASHBOARD ADMIN (Segera Dibuat)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : AdminAuthPage(onLoginSuccess: () => _setLoginStatus(true)),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: const Color(
          0xFFAE7EFD,
        ), // Warna Ungu Lavender saat diklik
        unselectedItemColor: const Color(
          0xFFC2C6C9,
        ), // Warna Abu saat tidak diklik
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
        ],
      ),
    );
  }
}
