import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/api.dart';

class CreateProduk extends StatefulWidget {
  const CreateProduk({super.key});

  @override
  State<CreateProduk> createState() => _CreateProdukState();
}

class _CreateProdukState extends State<CreateProduk> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController namaBarangController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  final TextEditingController gambarController = TextEditingController(); // TAMBAHAN

  bool isLoading = false;

  Future<void> createProduk() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(Barang.tambah),
        body: {
          "nama_barang": namaBarangController.text,
          "harga": hargaController.text,
          "stok": stokController.text,
          "gambar": gambarController.text, // KIRIM KE PHP
        },
      );

      print("Respon Tambah: ${response.body}");

      final data = json.decode(response.body);

      if (data['status'] == true || data['success'] == true) {
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Produk berhasil ditambahkan"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? "Gagal menambahkan produk"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print("Error Tambah: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Terjadi kesalahan koneksi: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    namaBarangController.dispose();
    hargaController.dispose();
    stokController.dispose();
    gambarController.dispose(); // JANGAN LUPA
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Produk Baru"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: isLoading
              ? null
              : () {
                  if (formKey.currentState!.validate()) {
                    createProduk();
                  }
                },
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : const Text(
                  "SIMPAN PRODUK",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _input(namaBarangController, "Nama Barang"),
                _input(hargaController, "Harga",
                    keyboardType: TextInputType.number),
                _input(stokController, "Stok",
                    keyboardType: TextInputType.number),

                // INPUT URL GAMBAR
                _input(gambarController, "URL Gambar"),

                const SizedBox(height: 10),

                // PREVIEW GAMBAR OTOMATIS
                if (gambarController.text.isNotEmpty)
                  SizedBox(
                    height: 120,
                    child: Image.network(
                      gambarController.text,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 80),
                    ),
                  ),

                const SizedBox(height: 20),
                const Text(
                  "Pastikan semua data terisi dengan benar sebelum menyimpan.",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: (_) => setState(() {}), // UPDATE PREVIEW
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: _getIcon(label),
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: (value) =>
            value == null || value.isEmpty ? "$label tidak boleh kosong" : null,
      ),
    );
  }

  Icon _getIcon(String label) {
    if (label.contains("Nama"))
      return const Icon(Icons.shopping_bag_outlined);
    if (label.contains("Harga"))
      return const Icon(Icons.monetization_on_outlined);
    if (label.contains("Stok"))
      return const Icon(Icons.inventory_2_outlined);
    if (label.contains("URL"))
      return const Icon(Icons.image_outlined);
    return const Icon(Icons.edit_note);
  }
}