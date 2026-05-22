class ItemModel {
  final int id;
  final String name;
  final String description;
  final String? imagePath; // Tambahkan atribut imagePath (bisa null)

  ItemModel({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath, // Masukkan ke constructor
  });

  // Konversi ke Map untuk disimpan ke SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imagePath': imagePath, // Simpan ke map
    };
  }

  // Konversi dari Map ke ItemModel
  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      imagePath: map['imagePath'], // Ambil dari Map
    );
  }
}