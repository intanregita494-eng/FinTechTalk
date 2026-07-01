import 'package:flutter/material.dart';
import 'db_helper.dart'; 

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final DbHelper dbHelper = DbHelper();

  List<dynamic> listCatatan = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await dbHelper.getCatatan();
      setState(() {
        listCatatan = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal memuat database lokal: $e';
        isLoading = false;
      });
    }
  }

  Future<void> tambahData(String nominal, String kategori) async {
    try {
      await dbHelper.insertCatatan(nominal, kategori);
      _showSnackBar('Data berhasil disimpan secara lokal', Colors.green);
      fetchData();
    } catch (e) {
      _showSnackBar('Gagal menyimpan data: $e', Colors.red);
    }
  }

  Future<void> editData(String id, String nominal, String kategori) async {
    try {
      int idInt = int.parse(id);
      await dbHelper.updateCatatan(idInt, nominal, kategori);
      _showSnackBar('Data lokal berhasil diubah', Colors.blue);
      fetchData();
    } catch (e) {
      _showSnackBar('Gagal mengubah data: $e', Colors.red);
    }
  }

  Future<void> hapusData(String id) async {
    bool? konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text('Yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      int idInt = int.parse(id);
      await dbHelper.deleteCatatan(idInt);
      _showSnackBar('Data lokal berhasil dihapus', Colors.orange);
      fetchData();
    } catch (e) {
      _showSnackBar('Gagal menghapus data: $e', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color, duration: const Duration(seconds: 2)),
    );
  }

  void tampilkanForm() {
    final nominalController = TextEditingController();
    String kategoriDipilih = 'Pemasukan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tambah Catatan Keuangan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      prefixText: 'Rp. ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: kategoriDipilih,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Pemasukan', 'Belanja']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (value) {
                      setModalState(() => kategoriDipilih = value!);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(12),
                      ),
                      onPressed: () async {
                        if (nominalController.text.isEmpty) {
                          _showSnackBar('Nominal tidak boleh kosong ya', Colors.deepOrange);
                          return;
                        }
                        Navigator.pop(context);
                        await tambahData(nominalController.text, kategoriDipilih);
                      },
                      child: const Text('Simpan'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void tampilkanFormEdit(Map catatan) {
    final nominalController = TextEditingController(text: catatan['nominal'].toString());
    String kategoriDipilih = catatan['kategori'].toString().toLowerCase() == 'pemasukan'
        ? 'Pemasukan'
        : 'Belanja';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Edit Catatan Keuangan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      prefixText: 'Rp. ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: kategoriDipilih,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Pemasukan', 'Belanja']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (value) {
                      setModalState(() => kategoriDipilih = value!);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(12),
                      ),
                      onPressed: () async {
                        if (nominalController.text.isEmpty) {
                          _showSnackBar('Nominal tidak boleh kosong ya', Colors.deepOrange);
                          return;
                        }
                        Navigator.pop(context);
                        await editData(
                          catatan['id'].toString(),
                          nominalController.text,
                          kategoriDipilih,
                        );
                      },
                      child: const Text('Update'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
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
        title: const Text('Aplikasi FinTechTalk'),
        centerTitle: true,
        backgroundColor: Colors.lightGreen,
        foregroundColor: Colors.black,
      ),
      body: RefreshIndicator(
        onRefresh: fetchData,
        child: _buildBody(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: tampilkanForm,
        backgroundColor: Colors.lightGreen,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Terjadi Kesalahan: $errorMessage', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: fetchData, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }
    
    if (listCatatan.isEmpty) {
      return const Center(child: Text('Belum ada catatan transaksi lokal'));
    }

   return ListView.builder(
  itemCount: listCatatan.length,
  itemBuilder: (context, index) {
    final Map<String, dynamic> catatan = listCatatan[index];
    final String kategori = catatan['kategori']?.toString() ?? '';
    final bool isPemasukan = kategori.toLowerCase() == 'pemasukan';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isPemasukan ? Colors.blue.shade100 : Colors.red.shade100,
          child: Icon(
            isPemasukan ? Icons.arrow_upward : Icons.arrow_downward,
            color: isPemasukan ? Colors.blue : Colors.red,
          ),
        ),
        title: Text(
          'Rp. ${catatan['nominal']}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text('Keterangan : $kategori'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueGrey),
              onPressed: () => tampilkanFormEdit(catatan),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => hapusData(catatan['id'].toString()),
            ),
          ],
        ),
      ),
    );
  },
);
}

}
