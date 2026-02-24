class BarangModel {
  final int id;
  final String nama_barang;
  final int harga;
  final int stok;
  final String? gambar; // nullable karena tidak wajib

  BarangModel({
    required this.id,
    required this.nama_barang,
    required this.harga,
    required this.stok,
    this.gambar,
  });

  factory BarangModel.fromJson(Map<String, dynamic> json) {
    return BarangModel(
      id: int.parse(json['id'].toString()),
      nama_barang: json['nama_barang'].toString(),
      harga: int.parse(json['harga'].toString()),
      stok: int.parse(json['stok'].toString()),
      gambar: json['gambar']?.toString(),
    );
  }

  static List<BarangModel> fromJsonList(List list) {
    return list.map((item) => BarangModel.fromJson(item)).toList();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_barang': nama_barang,
        'harga': harga,
        'stok': stok,
        'gambar': gambar,
      };
}