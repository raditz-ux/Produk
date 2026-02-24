import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:radit_hilang_arah/models/api.dart';
import 'package:radit_hilang_arah/models/mproduk.dart';
import 'package:radit_hilang_arah/ui/produk_page.dart';
import 'package:radit_hilang_arah/ui/produk_form.dart';

class ProdukDetail extends StatefulWidget {
  final BarangModel? produk;
  const ProdukDetail({super.key, this.produk});

  @override
  State<ProdukDetail> createState() => _ProdukDetailState();
}

class _ProdukDetailState extends State<ProdukDetail> {

  Future<bool> hapusData() async {
    try {
      final response = await http.post(
        Uri.parse(Barang.hapus),
        body: {
          "id": widget.produk?.id.toString(),
        },
      );

      final result = json.decode(response.body);

      if (result['status'] == true || result['success'] == true) {
        return true;
      }

    } catch (e) {
      debugPrint("Error Hapus: $e");
    }
    return false;
  }

  void konfirmasiHapus() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Produk"),
        content: const Text("Yakin ingin menghapus produk ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              bool sukses = await hapusData();
              if (sukses && mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ProdukPage()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produk = widget.produk;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // ===== GAMBAR PRODUK =====
            if (produk != null && produk.gambar != null && produk.gambar!.isNotEmpty)
  ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.network(
      produk.gambar!,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.broken_image, size: 100),
    ),
  ),
            const SizedBox(height: 20),

            _buildText("ID Produk", produk?.id.toString() ?? "-"),
            _buildText("Nama Barang", produk?.nama_barang ?? "-"),
            _buildText("Stok", produk?.stok.toString() ?? "-"),
            _buildText("Harga", "Rp ${produk?.harga ?? 0}", bold: true),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProdukForm(produk: produk),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange),
                  child: const Text("EDIT",
                      style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  onPressed: () => konfirmasiHapus(),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red),
                  child: const Text("HAPUS",
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildText(String label, String value,
      {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            "$label : ",
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}