class shoeService {
  int _id;
  String _type;
  String _deskripsi;
  int _harga;
  final String _imagePath; // 🔹 Tambahan: path gambar
  double rating;

  shoeService({
    required int id,
    required String type,
    required String deskripsi,
    required int harga,
    required String imagePath, // 🔹 Tambahan: path gambar wajib diisi
    this.rating = 0.0,
  })  : _id = id,
        _type = type,
        _deskripsi = deskripsi,
        _harga = harga,
        _imagePath = imagePath;

  // Getter
  int get id => _id;
  String get type => _type;
  String get deskripsi => _deskripsi;
  int get harga => _harga;
  String get imagePath => _imagePath; // 🔹 Getter untuk imagePath

  // Setter
  set id(int value) {
    if (value > 0) _id = value;
  }

  set type(String value) {
    if (value.isNotEmpty) _type = value;
  }

  set deskripsi(String value) {
    if (value.isNotEmpty) _deskripsi = value;
  }

  set harga(int value) {
    if (value > 0) _harga = value;
  }

  set imagePath(String value) {
    // imagePath is final and cannot be reassigned.
    // If you need a mutable imagePath, remove 'final' from the field declaration.
  }

  // Method
  void displayInfo() {
    print(
      "ID: $_id, Nama: $_type, Deskripsi: $_deskripsi, Harga: $_harga, Gambar: $_imagePath",
    );
  }
}
