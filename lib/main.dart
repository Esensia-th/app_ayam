import 'package:flutter/material.dart';
import 'main_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ayam Segar Desa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Menggunakan Hitam Pekat (#1B1A1B) sebagai warna utama tema
        primaryColor: const Color(0xFF1B1A1B),
        scaffoldBackgroundColor: const Color(0xFFF6F7F5),
        useMaterial3: true, // Menggunakan desain Material 3 yang lebih modern
      ),
      home: const MainPage(),
    );
  }
}
