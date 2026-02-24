import 'package:flutter/material.dart';
import 'package:radit_hilang_arah/models/mproduk.dart';
import 'package:radit_hilang_arah/ui/produk_detail.dart';

class ProdukForm extends StatefulWidget {
  final BarangModel? produk;

  const ProdukForm({super.key, this.produk});

  @override
  State<ProdukForm> createState() => _ProdukFormState();
}

class _ProdukFormState extends State<ProdukForm> {
  final _namaBarangController = TextEditingController();
  final _hargaBarangController = TextEditingController();
  final _stokBarangController = TextEditingController();
  final _gambarController = TextEditingController(); // TAMBAHAN

  @override
  void initState() {
    super.initState();
    if (widget.produk != null) {
      _namaBarangController.text = widget.produk!.nama_barang;
      _hargaBarangController.text = widget.produk!.harga.toString();
      _stokBarangController.text = widget.produk!.stok.toString();
      _gambarController.text = widget.produk!.gambar ?? "";
    }
  }

  @override
  void dispose() {
    _namaBarangController.dispose();
    _hargaBarangController.dispose();
    _stokBarangController.dispose();
    _gambarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.produk != null ? "Ubah Produk" : "Tambah Produk"),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            _textboxNamaBarang(),
            const SizedBox(height: 12),
            _textboxHargaBarang(),
            const SizedBox(height: 12),
            _textboxStokBarang(),
            const SizedBox(height: 12),
            _textboxGambar(), // TAMBAHAN
            const SizedBox(height: 20),

            // PREVIEW GAMBAR
            if (_gambarController.text.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _gambarController.text,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 100),
                ),
              ),

            const SizedBox(height: 25),
            _tombolSimpan(),
          ],
        ),
      ),
    );
  }

  Widget _textboxNamaBarang() {
    return TextField(
      decoration: const InputDecoration(labelText: "Nama Barang"),
      controller: _namaBarangController,
    );
  }

  Widget _textboxHargaBarang() {
    return TextField(
      decoration: const InputDecoration(labelText: "Harga"),
      keyboardType: TextInputType.number,
      controller: _hargaBarangController,
    );
  }

  Widget _textboxStokBarang() {
    return TextField(
      decoration: const InputDecoration(labelText: "Stok"),
      keyboardType: TextInputType.number,
      controller: _stokBarangController,
    );
  }

  Widget _textboxGambar() {
    return TextField(
      decoration: const InputDecoration(labelText: "URL Gambar"),
      controller: _gambarController,
      onChanged: (value) {
        setState(() {}); // supaya preview update realtime
      },
    );
  }

  Widget _tombolSimpan() {
    return ElevatedButton(
      onPressed: () {
        BarangModel dataBaru = BarangModel(
          id: widget.produk?.id ?? 0,
          nama_barang: _namaBarangController.text,
          harga: int.tryParse(_hargaBarangController.text) ?? 0,
          stok: int.tryParse(_stokBarangController.text) ?? 0,
          gambar: _gambarController.text.isEmpty
              ? null
              : _gambarController.text,
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProdukDetail(produk: dataBaru),
          ),
        );
      },
      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
      child: Text(
        widget.produk != null ? "UBAH" : "SIMPAN",
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}