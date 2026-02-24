import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

import '../models/mproduk.dart';
import '../models/api.dart';

class EditProduk extends StatefulWidget {
  final BarangModel produk;

  const EditProduk({super.key, required this.produk});

  @override
  State<EditProduk> createState() => _EditProdukState();
}

class _EditProdukState extends State<EditProduk> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController namaBarangController;
  late TextEditingController hargaController;
  late TextEditingController stokController;
  late TextEditingController gambarController; // TAMBAHAN

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    namaBarangController =
        TextEditingController(text: widget.produk.nama_barang);
    hargaController =
        TextEditingController(text: widget.produk.harga.toString());
    stokController =
        TextEditingController(text: widget.produk.stok.toString());
    gambarController =
        TextEditingController(text: widget.produk.gambar ?? "");
  }

  Future<void> updateProduk() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(Barang.edit),
        body: {
          "id": widget.produk.id.toString(),
          "nama_barang": namaBarangController.text,
          "harga": hargaController.text,
          "stok": stokController.text,
          "gambar": gambarController.text, // TAMBAHAN DIKIRIM
        },
      );

      final data = json.decode(response.body);

      if (data['status'] == true || data['success'] == true) {
        Fluttertoast.showToast(
          msg: "Perubahan Berhasil Disimpan",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        Navigator.pop(context, true);
      } else {
        _showError(data['message'] ?? "Gagal memperbarui data");
      }
    } catch (e) {
      _showError("Koneksi gagal: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    Fluttertoast.showToast(
        msg: msg, backgroundColor: Colors.red, textColor: Colors.white);
  }

  @override
  void dispose() {
    namaBarangController.dispose();
    hargaController.dispose();
    stokController.dispose();
    gambarController.dispose(); // TAMBAHAN
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Produk"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildTextField(
                    namaBarangController, "Nama Barang", Icons.shopping_bag, false),
                const SizedBox(height: 12),
                _buildTextField(
                    hargaController, "Harga", Icons.attach_money, true),
                const SizedBox(height: 12),
                _buildTextField(
                    stokController, "Stok", Icons.inventory, true),
                const SizedBox(height: 12),
                _buildTextField(
                    gambarController, "URL Gambar", Icons.image, false),
                const SizedBox(height: 20),

                // PREVIEW GAMBAR OTOMATIS
                if (gambarController.text.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      gambarController.text,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 100),
                    ),
                  ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _isLoading ? null : updateProduk,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "SIMPAN PERUBAHAN",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon, bool isNumber) {
    return TextFormField(
      controller: controller,
      keyboardType:
          isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty)
          return "$label tidak boleh kosong";
        return null;
      },
      onChanged: (value) {
        setState(() {}); // supaya preview gambar update realtime
      },
    );
  }
}