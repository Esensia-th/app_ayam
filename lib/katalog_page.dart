import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class KatalogPage extends StatefulWidget {
  const KatalogPage({super.key});

  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  // Definisi Palet Warna
  static const Color colorBg = Color(0xFFF6F7F5);
  static const Color colorPrimary = Color(
    0xFFCEE36B,
  ); // Hijau Limau untuk "TERSEDIA"
  static const Color colorNeutral = Color(0xFFC2C6C9);
  static const Color colorAccent = Color(0xFFAE7EFD);
  static const Color colorTextSecondary = Color(0xFF756B5F);
  static const Color colorTextPrimary = Color(0xFF1B1A1B);

  // Variabel untuk Search dan Future (Agar server tidak di-spam saat mengetik)
  late Future<List<dynamic>> _katalogFuture;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Memanggil API HANYA SEKALI saat halaman dimuat
    _katalogFuture = fetchKatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<dynamic>> fetchKatalog() async {
    final response = await http.get(
      Uri.parse('http://192.168.1.10:8000/api/katalog-ayam'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Error Laravel! Status: ${response.statusCode}, Detail: ${response.body}',
      );
    }
  }

  String formatRupiah(int number) {
    return "Rp ${number.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorBg,
      appBar: AppBar(
        title: const Text(
          'AYAM SEGAR DESA',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: colorBg,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: colorTextPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ==========================================
          // 1. FITUR SEARCH BAR DI BAGIAN ATAS
          // ==========================================
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                // Memperbarui layar setiap kali user mengetik huruf
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari potongan ayam...',
                hintStyle: const TextStyle(color: colorTextSecondary),
                prefixIcon: const Icon(Icons.search, color: colorTextPrimary),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 20,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(
                    color: colorNeutral.withValues(alpha: 0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                    color: colorTextPrimary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // ==========================================
          // 2. DAFTAR KATALOG AYAM
          // ==========================================
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _katalogFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: colorAccent),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Terjadi kesalahan: ${snapshot.error}',
                      style: const TextStyle(color: colorTextSecondary),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada ayam yang dijual hari ini.',
                      style: TextStyle(
                        fontSize: 16,
                        color: colorTextSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }

                // Logika Filter: Menyaring data ayam sesuai huruf yang diketik di Search Bar
                final allAyam = snapshot.data!;
                final dataAyam = allAyam.where((ayam) {
                  final namaAyam = ayam['jenis_potongan']
                      .toString()
                      .toLowerCase();
                  return namaAyam.contains(_searchQuery);
                }).toList();

                // Jika kata yang dicari tidak ditemukan
                if (dataAyam.isEmpty) {
                  return const Center(
                    child: Text(
                      'Ayam yang dicari tidak ditemukan.',
                      style: TextStyle(
                        color: colorTextSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.62, // Disesuaikan agar muat tombol
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                  ),
                  itemCount: dataAyam.length,
                  itemBuilder: (context, index) {
                    final ayam = dataAyam[index];
                    final bool isHabis = ayam['status_stok'] == 'Habis';

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorNeutral.withValues(alpha: 0.5),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorTextPrimary.withValues(alpha: 0.03),
                            spreadRadius: 1,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // --- BAGIAN GAMBAR & BADGE ---
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                              child: Container(
                                color: colorBg,
                                child: Stack(
                                  children: [
                                    ayam['kode_gambar'] != null
                                        ? Center(
                                            child: Image.asset(
                                              'assets/images/${ayam['kode_gambar']}',
                                              fit: BoxFit.contain,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => const Icon(
                                                    Icons.broken_image,
                                                    color: colorNeutral,
                                                    size: 50,
                                                  ),
                                            ),
                                          )
                                        : const Center(
                                            child: Icon(
                                              Icons.fastfood,
                                              color: colorNeutral,
                                              size: 50,
                                            ),
                                          ),

                                    // BADGE "TERSEDIA" (Hijau) ATAU "HABIS" (Merah)
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          // Ubah warna: Merah jika habis, Hijau Limau jika tersedia
                                          color: isHabis
                                              ? Colors.redAccent
                                              : colorPrimary,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          isHabis ? "HABIS" : "TERSEDIA",
                                          style: TextStyle(
                                            color: isHabis
                                                ? Colors.white
                                                : colorTextPrimary, // Teks putih jika merah, hitam jika hijau
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // --- BAGIAN TEKS DAN HARGA ---
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ayam['jenis_potongan'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: colorTextPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  formatRupiah(ayam['harga_per_kg']),
                                  style: const TextStyle(
                                    color: colorAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // --- TOMBOL BELI ---
                                SizedBox(
                                  width: double.infinity,
                                  height: 40,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      // Warna Abu jika habis, Hitam jika tersedia
                                      backgroundColor: isHabis
                                          ? colorNeutral
                                          : colorTextPrimary,
                                      foregroundColor: isHabis
                                          ? colorTextSecondary
                                          : colorBg,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    // Tombol dinonaktifkan (null) sehingga tidak bisa dipencet jika stok habis
                                    onPressed: isHabis ? null : () {},
                                    child: Text(
                                      isHabis ? 'STOK HABIS' : 'PESAN',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
