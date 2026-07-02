import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemCodeController = TextEditingController();
  final TextEditingController _itemCategoryController = TextEditingController();
  final TextEditingController _itemStockController = TextEditingController();

  @override
  void dispose() {
    _itemNameController.dispose();
    _itemCodeController.dispose();
    _itemCategoryController.dispose();
    _itemStockController.dispose();
    super.dispose();
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xff081125),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0x3300D4FF)),
          ),
          title: const Row(
            children: [
              Icon(Icons.power_settings_new_rounded, color: Colors.amberAccent),
              SizedBox(width: 10),
              Text("Konfirmasi Logout", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            "Yakin mau logout cuy?",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await FirebaseAuth.instance.signOut();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade700,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Logout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addInventoryItem() async {
    if (_itemNameController.text.trim().isEmpty ||
        _itemCodeController.text.trim().isEmpty ||
        _itemCategoryController.text.trim().isEmpty ||
        _itemStockController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Semua data barang wajib diisi!"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('inventory').add({
        'item_name': _itemNameController.text.trim(),
        'item_code': _itemCodeController.text.trim().toUpperCase(),
        'category': _itemCategoryController.text.trim(),
        'stock': int.parse(_itemStockController.text.trim()),
        'updated_at': Timestamp.now(),
      });

      if (!mounted) return;
      Navigator.pop(context); 
      _clearControllers();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Barang berhasil ditambahkan ke inventaris"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menambahkan barang: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _updateInventoryItem(String docId) async {
    if (_itemNameController.text.trim().isEmpty ||
        _itemCodeController.text.trim().isEmpty ||
        _itemCategoryController.text.trim().isEmpty ||
        _itemStockController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Semua field wajib diisi!"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('inventory').doc(docId).update({
        'item_name': _itemNameController.text.trim(),
        'item_code': _itemCodeController.text.trim().toUpperCase(),
        'category': _itemCategoryController.text.trim(),
        'stock': int.parse(_itemStockController.text.trim()),
        'updated_at': Timestamp.now(),
      });

      if (!mounted) return;
      Navigator.pop(context);
      _clearControllers();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data barang berhasil diperbarui"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memperbarui barang: $e"), backgroundColor: Colors.redAccent),
      );
    }
  }

  void _showDeleteConfirmation(String docId, String itemName) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xff081125),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.transparent),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              SizedBox(width: 10),
              Text("Konfirmasi Hapus", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            "Yakin cuy mau hapus data ini? ($itemName)",
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('inventory').doc(docId).delete();
                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Barang udah dihapus cuy dari sistem"),
                    backgroundColor: Colors.orangeAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Hapus", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _clearControllers() {
    _itemNameController.clear();
    _itemCodeController.clear();
    _itemCategoryController.clear();
    _itemStockController.clear();
  }

  void _showItemFormDialog({String? docId, Map<String, dynamic>? currentData}) {
    final bool isEdit = docId != null && currentData != null;

    if (isEdit) {
      _itemNameController.text = currentData['item_name'] ?? '';
      _itemCodeController.text = currentData['item_code'] ?? '';
      _itemCategoryController.text = currentData['category'] ?? '';
      _itemStockController.text = (currentData['stock'] ?? 0).toString();
    } else {
      _clearControllers();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xff081125),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xff00D4FF), width: 1.5),
          ),
          title: Text(
            isEdit ? "EDIT DATA INVENTARIS" : "TAMBAH BARANG BARU",
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 18, 
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              shadows: [Shadow(color: Color(0x8000D4FF), blurRadius: 8)],
            ),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  _buildDialogTextField(_itemCodeController, "Kode Barang (Contoh: BRG-01)", Icons.qr_code_rounded),
                  const SizedBox(height: 16),
                  _buildDialogTextField(_itemNameController, "Nama Barang", Icons.inventory_2_outlined),
                  const SizedBox(height: 16),
                  _buildDialogTextField(_itemCategoryController, "Kategori (Contoh: Elektronik,Aksesoris)", Icons.category_outlined),
                  const SizedBox(height: 16),
                  _buildDialogTextField(_itemStockController, "Jumlah Stok", Icons.layers_outlined, isNumber: true),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _clearControllers();
              },
              child: const Text("Batal", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(width: 8),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: ElevatedButton(
                onPressed: () => isEdit ? _updateInventoryItem(docId) : _addInventoryItem(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0052FF),
                  foregroundColor: Colors.white,
                  shadowColor: const Color(0xff00D4FF),
                  elevation: 5,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Simpan Data", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogTextField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xff00D4FF), size: 22),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        filled: true,
        fillColor: const Color(0xff030712),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0x3300D4FF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xff00D4FF), width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Kita pantau status autentikasi secara real-time menggunakan StreamBuilder
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // 1. Tampilkan loading jika Firebase sedang memeriksa status sesi
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xff030712),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xff00D4FF)),
            ),
          );
        }

        // 2. Jika setelah diperiksa ternyata memang tidak ada user, baru tampilkan pesan ini
        if (!authSnapshot.hasData || authSnapshot.data == null) {
          return const Scaffold(
            backgroundColor: Color(0xff030712),
            body: Center(
              child: Text(
                'Tidak ada user yang login', 
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          );
        }

        // 3. Ambil data user yang valid dari snapshot
        final User currentUser = authSnapshot.data!;

        // 4. Kembalikan struktur UI utama jika user sudah terdeteksi aktif
        return Scaffold(
          backgroundColor: const Color(0xff030712),
          floatingActionButton: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: FloatingActionButton(
              onPressed: () => _showItemFormDialog(), 
              backgroundColor: const Color(0xff0052FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.add_rounded, size: 30),
            ),
          ),
          body: Stack(
            children: [
              Container(
                height: 260,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff081125), Color(0xff030712)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                ),
              ),
              
              Positioned(
                top: -50,
                left: -20,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xff00D4FF).withValues(alpha: 0.1),
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "COMPANY DASHBOARD",
                                style: TextStyle(color: Color(0xff00D4FF), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2.5),
                              ),
                              SizedBox(height: 6),
                              Text(
                                "Sistem Inventaris",
                                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                              ),
                            ],
                          ),
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 24),
                                onPressed: () => _showLogoutConfirmation(context), 
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get(),
                      builder: (context, snapshot) {
                        String name = "Memuat...";
                        String email = "...";

                        if (snapshot.hasData && snapshot.data!.exists) {
                          final userData = snapshot.data!.data() as Map<String, dynamic>;
                          name = userData['name'] ?? 'User';
                          email = userData['email'] ?? '';
                        }

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xee081125), Color(0xee050a18)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0x2200D4FF)),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 10))
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(colors: [Color(0xff0052FF), Color(0xff00D4FF)]),
                                  ),
                                  child: const CircleAvatar(
                                    radius: 26,
                                    backgroundColor: Color(0xff030712),
                                    child: Icon(Icons.person_rounded, color: Color(0xff00D4FF), size: 28),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                      const SizedBox(height: 4),
                                      Text(email, style: const TextStyle(color: Colors.grey, fontSize: 13, letterSpacing: 0.2)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 26),
                      child: Text(
                        "DAFTAR BARANG PERUSAHAAN",
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('inventory')
                            .orderBy('updated_at', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator(color: Color(0xff00D4FF)));
                          }

                          if (snapshot.hasError) {
                            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                          }

                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.inventory_2_outlined, color: Colors.grey, size: 60),
                                  SizedBox(height: 14),
                                  Text("Belum ada data barang di inventaris", style: TextStyle(color: Colors.grey, fontSize: 14)),
                                ],
                              ),
                            );
                          }

                          final items = snapshot.data!.docs;

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index].data() as Map<String, dynamic>;
                              final String docId = items[index].id;
                              final String itemName = item['item_name'] ?? '-';
                              final String itemCode = item['item_code'] ?? '-';
                              final String category = item['category'] ?? '-';
                              final int stock = item['stock'] ?? 0;

                              bool isLowStock = stock <= 5;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xff081125),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: isLowStock ? const Color(0x33ef4444) : const Color(0x11ffffff)),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  leading: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isLowStock ? const Color(0x15ef4444) : const Color(0x1000d4ff),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.layers_outlined, 
                                      color: isLowStock ? Colors.redAccent : const Color(0xff00D4FF),
                                    ),
                                  ),
                                  title: Text(
                                    itemName,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      "$itemCode   •   $category",
                                      style: const TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 0.3),
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isLowStock ? const Color(0x22ef4444) : const Color(0x2210b981),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isLowStock ? Colors.redAccent.withOpacity(0.3) : Colors.greenAccent.withOpacity(0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          "Stok: $stock",
                                          style: TextStyle(
                                            color: isLowStock ? Colors.redAccent : Colors.greenAccent,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: IconButton(
                                          icon: const Icon(Icons.edit_outlined, color: Color(0xff00D4FF), size: 20),
                                          onPressed: () => _showItemFormDialog(docId: docId, currentData: item),
                                        ),
                                      ),
                                      MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                          onPressed: () => _showDeleteConfirmation(docId, itemName),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}