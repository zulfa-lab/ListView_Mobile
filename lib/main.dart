import 'dart:convert';
import 'dart:io'; // <- TAMBAHKAN INI untuk membaca File gambar
import 'package:flutter/material.dart';
import 'package:list/item_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart'; // <- TAMBAHKAN INI

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi List Item',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ItemListPage(),
    );
  }
}

class ItemListPage extends StatefulWidget {
  const ItemListPage({super.key});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  List<ItemModel> _items = [];
  List<ItemModel> _filteredItems = []; 
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _searchController = TextEditingController(); 

  // Variabel untuk menampung sementara file gambar yang dipilih di dialog
  XFile? _selectedImage; 

  final List<ItemModel> _dummyItems = [
    ItemModel(id: 1, name: 'Laptop', description: 'Laptop gaming'),
    ItemModel(id: 2, name: 'Mouse', description: 'Mouse wireless'),
    ItemModel(id: 3, name: 'Keyboard', description: 'Keyboard mechanical'),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi pickImage untuk mengambil gambar dari galeri HP
  Future<void> _pickImage(StateSetter setDialogState) async {
    final ImagePicker picker = ImagePicker();
    // Mengambil gambar dari galeri, ganti ImageSource.camera jika ingin lewat kamera
    final XFile? image = await picker.pickImage(source: ImageSource.gallery); 
    
    if (image != null) {
      // Menggunakan setDialogState agar tampilan di dalam AlertDialog ikut ter-update
      setDialogState(() {
        _selectedImage = image;
      });
    }
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = List.from(_items);
      } else {
        _filteredItems = _items
            .where((item) =>
                item.name.toLowerCase().contains(query.toLowerCase()) ||
                item.description.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? itemsString = prefs.getString('items_list');

    if (itemsString != null) {
      List<dynamic> itemsMap = json.decode(itemsString);
      setState(() {
        _items = itemsMap.map((item) => ItemModel.fromMap(item)).toList(); 
        _filteredItems = List.from(_items); 
      });
    } else {
      setState(() {
        _items = List.from(_dummyItems);
        _filteredItems = List.from(_dummyItems); 
      });
      await _saveData(); 
    }
  }

  Future<void> _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> itemsMap = 
       _items.map((item) => item.toMap()).toList();
    String itemsString = json.encode(itemsMap);
    await prefs.setString('items_list', itemsString);
  }

  Future<void> _addItem() async {
    if (_nameController.text.isEmpty || _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan deskripsi tidak boleh kosong!')),
      );
      return;
    }

    int newId = _items.isNotEmpty ? _items.last.id + 1 : 1;
    ItemModel newItem = ItemModel(
      id: newId,
      name: _nameController.text,
      description: _descController.text,
      imagePath: _selectedImage?.path, // <- Simpan path gambar ke model jika ada
    );

    setState(() {
      _items.add(newItem);
    });

    await _saveData();
    _filterItems(_searchController.text); 

    _nameController.clear();
    _descController.clear();
    _selectedImage = null; // Reset gambar setelah disimpan

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item berhasil ditambahkan!')),
    );
  }

  Future<void> _deleteItem(int id) async {
    setState(() {
      _items.removeWhere((item) => item.id == id);
    });
    await _saveData();
    _filterItems(_searchController.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item berhasil dihapus!')),
    );
  }

  void _showAddDialog() {
    _selectedImage = null; // Pastikan kosong setiap kali dialog dibuka baru
    
    showDialog(
      context: context,
      builder: (context) {
        // Gunakan StatefulBuilder agar UI dialog bisa berubah saat gambar dipilih
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Item Baru'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nama Item'),
                    ),
                    TextField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: 'Deskripsi Item'),
                    ),
                    const SizedBox(height: 15),
                    
                    // Box preview gambar sebelum di-upload
                    Container(
                      width: double.infinity,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[400]!),
                      ),
                      child: _selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(_selectedImage!.path),
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Center(child: Text('Belum ada gambar')),
                    ),
                    const SizedBox(height: 10),
                    
                    // Tombol pemicu galeri
                    TextButton.icon(
                      onPressed: () => _pickImage(setDialogState),
                      icon: const Icon(Icons.image),
                      label: const Text('Pilih Gambar dari Galeri'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: _addItem,
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Item'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _filterItems(value), 
              decoration: InputDecoration(
                labelText: 'Cari Nama atau Deskripsi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterItems('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          Expanded(
            child: _filteredItems.isEmpty
                ? const Center(
                    child: Text('Data tidak ditemukan atau masih kosong.'),
                  )
                : ListView.builder(
                    itemCount: _filteredItems.length, 
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index]; 
                      
                      // Cek apakah data memiliki path gambar valid
                      final bool hasImage = item.imagePath != null && item.imagePath!.isNotEmpty;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          // Modifikasi CircleAvatar agar bisa memuat gambar file lokal
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            backgroundImage: hasImage ? FileImage(File(item.imagePath!)) : null,
                            child: hasImage 
                                ? null // Hilangkan teks ID jika ada gambarnya
                                : Text('${item.id}', style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(item.description),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteItem(item.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: 'Tambah Item',
        child: const Icon(Icons.add),
      ),
    );
  }
}