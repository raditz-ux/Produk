import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:radit_hilang_arah/models/mproduk.dart';
import '../models/api.dart';

import 'produk_edit.dart';
import 'produk_create.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<BarangModel>> produkList;

  @override
  void initState() {
    super.initState();
    produkList = getProdukList();
  }

  // ================= GET DATA =================
  Future<List<BarangModel>> getProdukList() async {
    final response = await http.get(Uri.parse(Barang.data));

    if (response.statusCode == 200) {
      final result = json.decode(response.body);

      if (result['status'] == true) {
        return BarangModel.fromJsonList(result['data']);
      } else {
        return [];
      }
    } else {
      throw Exception('Gagal mengambil data produk');
    }
  }

  // ================= DELETE =================
  Future<void> deleteProduk(int id) async {
    try {
      final response = await http.post(
        Uri.parse(Barang.hapus),
        body: {'id': id.toString()},
      );

      final result = json.decode(response.body);

      if (result['status'] == true || result['success'] == true) {
        setState(() {
          produkList = getProdukList();
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produk berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${result['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan koneksi')),
      );
    }
  }

  // ================= DETAIL =================
  void _showDetail(BarangModel produk) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  "Detail Produk",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              const SizedBox(height: 10),

              // GAMBAR
              if (produk.gambar != null && produk.gambar!.isNotEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Image.network(
                      produk.gambar!,
                      height: 120,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.image_not_supported, size: 80);
                      },
                    ),
                  ),
                ),

              _buildDetailRow("ID Produk", produk.id.toString()),
              _buildDetailRow("Nama Barang", produk.nama_barang),
              _buildDetailRow("Harga", "Rp ${produk.harga}"),
              _buildDetailRow("Stok", "${produk.stok} unit"),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Tutup",
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text("$label: ",
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Produk'),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: FutureBuilder<List<BarangModel>>(
        future: produkList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data produk kosong'));
          }

          final data = snapshot.data!;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final produk = data[index];

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  // ================= GAMBAR LIST =================
                  leading: produk.gambar != null &&
                          produk.gambar!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            produk.gambar!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) {
                              return const Icon(
                                  Icons.image_not_supported);
                            },
                          ),
                        )
                      : const Icon(Icons.image),

                  title: Text(
                    produk.nama_barang,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                      'Harga: Rp ${produk.harga} | Stok: ${produk.stok}'),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility,
                            color: Colors.blue),
                        onPressed: () => _showDetail(produk),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.red),
                        onPressed: () => _confirmDelete(produk),
                      ),
                    ],
                  ),
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditProduk(produk: produk),
                      ),
                    );

                    if (result == true) {
                      setState(() {
                        produkList = getProdukList();
                      });
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const CreateProduk()),
          );

          if (result == true) {
            setState(() {
              produkList = getProdukList();
            });
          }
        },
      ),
    );
  }

  void _confirmDelete(BarangModel produk) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Produk'),
        content:
            Text('Yakin ingin menghapus ${produk.nama_barang}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteProduk(produk.id);
            },
            child: const Text('Hapus',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}