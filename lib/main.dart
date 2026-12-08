
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const PitStopApp());
}

const Color primaryRed = Color(0xFFB82032);
const Color darkRed = Color(0xFF92202D);
const Color softPink = Color(0xFFFFEAEC);
const Color backgroundColor = Color(0xFFF6F6F9);

class Sparepart {
  String nama;
  String kategori;
  int harga;
  int stok;
  Uint8List? foto;

  Sparepart({
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.stok,
    this.foto,
  });
}

class PitStopApp extends StatelessWidget {
  const PitStopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PitStop',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryRed,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedPage = 0;

  final List<Sparepart> spareparts = [
    Sparepart(
      nama: 'Oli Mesin 10W-40',
      kategori: 'Oli',
      harga: 55000,
      stok: 20,
    ),
    Sparepart(
      nama: 'Kampas Rem Depan',
      kategori: 'Rem',
      harga: 35000,
      stok: 15,
    ),
    Sparepart(
      nama: 'Busi Motor',
      kategori: 'Kelistrikan',
      harga: 18000,
      stok: 30,
    ),
    Sparepart(
      nama: 'Rantai Motor',
      kategori: 'Rantai',
      harga: 85000,
      stok: 10,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 65,
        title: const Text(
          'Pajri | IF-A 24 – PitStop',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primaryRed,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),

      body: selectedPage == 0
          ? HomePage(
              spareparts: spareparts,
              onChanged: () => setState(() {}),
            )
          : const ProfilePage(),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(22),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: softPink,
          selectedIndex: selectedPage,
          onDestinationSelected: (index) {
            setState(() {
              selectedPage = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: primaryRed),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: primaryRed),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ================= HOME PAGE =================

class HomePage extends StatefulWidget {
  final List<Sparepart> spareparts;
  final VoidCallback onChanged;

  const HomePage({
    super.key,
    required this.spareparts,
    required this.onChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();

  String kategori = 'Oli';
  Uint8List? selectedImage;

  int currentIndex = 0;
  bool isEditing = false;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      length: 2,
      vsync: this,
    );

    if (widget.spareparts.isNotEmpty) {
      loadData(0);
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    super.dispose();
  }

  void loadData(int index) {
    if (widget.spareparts.isEmpty) return;

    currentIndex = index.clamp(
      0,
      widget.spareparts.length - 1,
    );

    final data = widget.spareparts[currentIndex];

    namaController.text = data.nama;
    hargaController.text = data.harga.toString();
    stokController.text = data.stok.toString();
    kategori = data.kategori;
    selectedImage = data.foto;

    isEditing = false;

    setState(() {});
  }

  void clearForm() {
    namaController.clear();
    hargaController.clear();
    stokController.clear();

    kategori = 'Oli';
    selectedImage = null;
    isEditing = true;

    setState(() {});
  }

  Future<void> pilihFoto() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();

        setState(() {
          selectedImage = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih foto. Silakan coba lagi.'),
        ),
      );
    }
  }

  void simpanData() {
    if (namaController.text.trim().isEmpty ||
        hargaController.text.trim().isEmpty ||
        stokController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data wajib diisi!'),
        ),
      );
      return;
    }

    final harga = int.tryParse(hargaController.text);
    final stok = int.tryParse(stokController.text);

    if (harga == null || stok == null ||
        harga < 0 || stok < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga dan stok harus berupa angka valid.'),
        ),
      );
      return;
    }

    final data = Sparepart(
      nama: namaController.text.trim(),
      kategori: kategori,
      harga: harga,
      stok: stok,
      foto: selectedImage,
    );

    setState(() {
      if (isEditing && currentIndex < widget.spareparts.length) {
        widget.spareparts[currentIndex] = data;
      } else {
        widget.spareparts.add(data);
        currentIndex = widget.spareparts.length - 1;
      }

      isEditing = false;
    });

    widget.onChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data sparepart berhasil disimpan!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void hapusData() {
    if (widget.spareparts.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus data ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              setState(() {
                widget.spareparts.removeAt(currentIndex);

                if (widget.spareparts.isNotEmpty) {
                  loadData(
                    currentIndex >= widget.spareparts.length
                        ? widget.spareparts.length - 1
                        : currentIndex,
                  );
                } else {
                  clearForm();
                  isEditing = false;
                }
              });

              widget.onChanged();
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: primaryRed),
            ),
          ),
        ],
      ),
    );
  }

  void cariData() {
    showDialog(
      context: context,
      builder: (context) {
        final searchController = TextEditingController();

        return AlertDialog(
          title: const Text('Cari Sparepart'),
          content: TextField(
            controller: searchController,
            decoration: const InputDecoration(
              hintText: 'Masukkan nama sparepart',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final index = widget.spareparts.indexWhere(
                  (item) => item.nama.toLowerCase().contains(
                    searchController.text.toLowerCase(),
                  ),
                );

                Navigator.pop(context);

                if (index != -1) {
                  loadData(index);
                  tabController.animateTo(0);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data tidak ditemukan!'),
                    ),
                  );
                }
              },
              child: const Text('Cari'),
            ),
          ],
        );
      },
    );
  }

  Widget buildCrudButton(
    IconData icon,
    String label,
    VoidCallback action,
  ) {
    return Expanded(
      child: InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: primaryRed,
                size: 25,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDataForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Form Data Sparepart',
            style: TextStyle(
              color: primaryRed,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          buildTextField(
            'Nama Sparepart',
            namaController,
            Icons.build,
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            value: kategori,
            decoration: inputDecoration(
              'Kategori',
              Icons.category,
            ),
            items: const [
              'Oli',
              'Rem',
              'Kelistrikan',
              'Rantai',
              'Ban',
              'Aksesoris',
              'Lainnya',
            ].map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  kategori = value;
                });
              }
            },
          ),

          const SizedBox(height: 15),

          buildTextField(
            'Harga (Rp)',
            hargaController,
            Icons.payments_outlined,
            number: true,
          ),

          const SizedBox(height: 15),

          buildTextField(
            'Stok',
            stokController,
            Icons.inventory_2_outlined,
            number: true,
          ),

          const SizedBox(height: 22),

          const Text(
            'Foto Sparepart',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                height: 100,
                width: 115,
                decoration: BoxDecoration(
                  color: softPink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.memory(
                          selectedImage!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.image,
                        size: 45,
                        color: primaryRed,
                      ),
              ),

              const SizedBox(width: 18),

              OutlinedButton.icon(
                onPressed: pilihFoto,
                icon: const Icon(Icons.photo_library),
                label: const Text('Pilih Foto'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkRed,
                  side: const BorderSide(color: darkRed),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: simpanData,
              style: ElevatedButton.styleFrom(
                backgroundColor: darkRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                isEditing ? 'Simpan Data' : 'Simpan Perubahan',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }

  Widget buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: number
          ? TextInputType.number
          : TextInputType.text,
      decoration: inputDecoration(label, icon),
    );
  }

  InputDecoration inputDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: darkRed,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFD9CACA),
        ),
      ),
    );
  }

  Widget buildListData() {
    if (widget.spareparts.isEmpty) {
      return const Center(
        child: Text('Belum ada data sparepart.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.spareparts.length,
      itemBuilder: (context, index) {
        final item = widget.spareparts[index];

        return Card(
          color: Colors.white,
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            onTap: () {
              loadData(index);
              tabController.animateTo(0);
            },
            leading: CircleAvatar(
              backgroundColor: softPink,
              backgroundImage: item.foto != null
                  ? MemoryImage(item.foto!)
                  : null,
              child: item.foto == null
                  ? const Icon(
                      Icons.build,
                      color: primaryRed,
                    )
                  : null,
            ),
            title: Text(
              item.nama,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${item.kategori} • Stok: ${item.stok}',
            ),
            trailing: Text(
              'Rp ${item.harga}',
              style: const TextStyle(
                color: primaryRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: tabController,
            labelColor: primaryRed,
            unselectedLabelColor: Colors.black54,
            indicatorColor: primaryRed,
            indicatorWeight: 3,
            tabs: const [
              Tab(
                icon: Icon(Icons.edit_note),
                text: 'Data',
              ),
              Tab(
                icon: Icon(Icons.table_chart),
                text: 'List Data',
              ),
            ],
          ),
        ),

        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              buildDataForm(),
              buildListData(),
            ],
          ),
        ),

        // CRUD DITEMPATKAN DI BAWAH AREA DATA

        Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              buildCrudButton(
                Icons.first_page,
                'First',
                () => loadData(0),
              ),
              buildCrudButton(
                Icons.chevron_left,
                'Prev',
                () => loadData(currentIndex - 1),
              ),
              buildCrudButton(
                Icons.chevron_right,
                'Next',
                () => loadData(currentIndex + 1),
              ),
              buildCrudButton(
                Icons.last_page,
                'Last',
                () => loadData(widget.spareparts.length - 1),
              ),
              buildCrudButton(
                Icons.refresh,
                'Refresh',
                () {
                  if (widget.spareparts.isNotEmpty) {
                    loadData(currentIndex);
                  } else {
                    clearForm();
                  }
                },
              ),
              buildCrudButton(
                Icons.add_circle_outline,
                'Tambah',
                () {
                  clearForm();
                  tabController.animateTo(0);
                },
              ),
              buildCrudButton(
                Icons.edit_outlined,
                'Edit',
                () {
                  if (widget.spareparts.isNotEmpty) {
                    setState(() {
                      isEditing = true;
                    });
                    tabController.animateTo(0);
                  }
                },
              ),
              buildCrudButton(
                Icons.delete_outline,
                'Hapus',
                hapusData,
              ),
              buildCrudButton(
                Icons.search,
                'Cari',
                cariData,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ================= PROFILE PAGE =================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  final List<Map<String, String>> anggota = const [
    {
      'nama': 'Pajri Muhammad',
      'npm': '5520124025',
    },
    {
      'nama': 'Aziz Arbiansyah',
      'npm': '5520124004',
    },
    {
      'nama': 'Nur Arifah',
      'npm': '5520124024',
    },
    {
      'nama': 'Galuh Pauline Nugraha',
      'npm': '5520124008',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const SizedBox(height: 30),

          // LOGO PROFILE

          Container(
            height: 115,
            width: 115,
            decoration: const BoxDecoration(
              color: softPink,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: primaryRed,
              size: 65,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'PitStop',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Aplikasi Pengelolaan Data Sparepart Motor',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 30),

          // INFORMASI KELOMPOK

          buildProfileInfo(
            Icons.groups,
            'Kelompok',
            'Pajri',
          ),

          const SizedBox(height: 12),

          buildProfileInfo(
            Icons.school,
            'Kelas',
            'IF-A 24',
          ),

          const SizedBox(height: 12),

          buildProfileInfo(
            Icons.inventory_2,
            'Aplikasi',
            'PitStop',
          ),

          const SizedBox(height: 20),

          // ANGGOTA KELOMPOK YANG BISA DIKLIK

          Card(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ExpansionTile(
              initiallyExpanded: false,
              leading: const CircleAvatar(
                backgroundColor: softPink,
                child: Icon(
                  Icons.groups,
                  color: primaryRed,
                ),
              ),
              title: const Text(
                'Anggota Kelompok',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: const Text(
                'Klik untuk melihat nama anggota',
              ),
              iconColor: primaryRed,
              collapsedIconColor: primaryRed,
              children: [
                const Divider(height: 1),

                ...List.generate(
                  anggota.length,
                  (index) {
                    final item = anggota[index];

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: softPink,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        item['nama']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        'NPM: ${item['npm']}',
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'PitStop © 2026',
            style: TextStyle(
              color: Colors.black45,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildProfileInfo(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: primaryRed,
            size: 25,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
