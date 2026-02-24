import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:radit_hilang_arah/models/api.dart';
import 'package:radit_hilang_arah/models/mproduk.dart';
import 'package:radit_hilang_arah/ui/produk_form.dart';
import 'package:radit_hilang_arah/ui/produk_detail.dart';

class ProdukPage extends StatefulWidget {
  const ProdukPage({Key? key}) : super(key: key);

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {

  late Future<List<BarangModel>> futureProduk;

  @override
  void initState() {
    super.initState();
    futureProduk = fetchProduk();
  }

  Future<List<BarangModel>> fetchProduk() async {
    final response = await http.get(Uri.parse(Barang.data));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return BarangModel.fromJsonList(data);
    } else {
      throw Exception("Gagal memuat data");
    }
  }

  Future<void> refreshData() async {
    setState(() {
      futureProduk = fetchProduk();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Produk'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProdukForm()),
              );

              if (result == true) {
                refreshData();
              }
            },
          )
        ],
      ),
      body: FutureBuilder<List<BarangModel>>(
        future: futureProduk,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi Kesalahan"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Data Kosong"));
          }

          final produkList = snapshot.data!;

          return RefreshIndicator(
            onRefresh: refreshData,
            child: ListView.builder(
              itemCount: produkList.length,
              itemBuilder: (context, index) {
                final produk = produkList[index];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: ListTile(
                    leading: (produk.gambar != null && produk.gambar!.isNotEmpty)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              produk.gambar!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.image_not_supported),
                            ),
                          )
                        : const Icon(Icons.shopping_bag, size: 40),

                    title: Text(produk.nama_barang),
                    subtitle: Text("Rp ${produk.harga} | Stok: ${produk.stok}"),

                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProdukDetail(produk: produk),
                        ),
                      );

                      if (result == true) {
                        refreshData();
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}