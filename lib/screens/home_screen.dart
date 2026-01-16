import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../models/scholarship.dart';
import '../services/auth_service.dart';
import '../models/application.dart';
import 'login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'add_scholarship_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final DataService _dataService = DataService();
  String _userRole = "mahasiswa";

  // Format mata uang IDR
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  void _checkRole() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('role') ?? "mahasiswa";

    // Debug print biar ketahuan di terminal apa role yang kebaca
    print("DEBUG: Role yang terbaca di Home = $role");

    if (mounted) {
      // Cek apakah layar masih aktif
      setState(() {
        _userRole = role;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? "Beasiswa ($_userRole)" : "Aktivitas"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await AuthService().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton:
          _userRole == 'admin' && _currentIndex == 0
              ? FloatingActionButton(
                onPressed: () async {
                  // Buka layar tambah, tunggu hasilnya
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddScholarshipScreen(),
                    ),
                  );
                  // Kalau sukses nambah, refresh halaman
                  if (result == true) setState(() {});
                },
                backgroundColor: Colors.blue,
                child: const Icon(Icons.add, color: Colors.white),
              )
              : null,
      body: _currentIndex == 0 ? _buildScholarshipList() : _buildActivityLogs(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: "Beasiswa",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: "Aktivitas",
          ),
        ],
      ),
    );
  }

  // --- WIDGET LIST BEASISWA ---
  Widget _buildScholarshipList() {
    return FutureBuilder<List<Scholarship>>(
      future: _dataService.getScholarships(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.isEmpty)
          return const Center(child: Text("Belum ada data"));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final item = snapshot.data![index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 4, // Tambahin shadow dikit biar popup
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start, // Biar icon sejajar sama teks paling atas
                      children: [
                        // --- SOLUSI OVERFLOW ---
                        // Pake Expanded biar teks ngisi sisa ruang kosong & turun baris kalau panjang
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2, // Batasi 2 baris
                            overflow:
                                TextOverflow
                                    .ellipsis, // Kasih titik-titik (...) kalau kepanjangan
                          ),
                        ),

                        // --- FITUR ADMIN (EDIT & DELETE) ---
                        if (_userRole == 'admin')
                          Row(
                            mainAxisSize:
                                MainAxisSize.min, // Biar Row gak makan tempat
                            children: [
                              // Tombol Edit
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                visualDensity:
                                    VisualDensity
                                        .compact, // Biar icon gak renggang
                                onPressed: () async {
                                  // Navigasi ke Form (Mode Edit karena bawa data item)
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => AddScholarshipScreen(
                                            scholarship: item,
                                          ),
                                    ),
                                  );
                                  // Kalau ada perubahan, refresh halaman
                                  if (result == true) setState(() {});
                                },
                              ),
                              // Tombol Hapus
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.redAccent,
                                ),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _confirmDelete(item.id),
                              ),
                            ],
                          ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: TextStyle(color: Colors.grey[600]),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),

                    // Chip untuk info Kuota & Harga
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.people,
                            size: 16,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Kuota: ${item.quota}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text("|", style: TextStyle(color: Colors.blue[200])),
                          const SizedBox(width: 12),
                          Text(
                            currencyFormatter.format(item.amount),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_userRole == 'mahasiswa') ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _showApplyDialog(context, item),
                          child: const Text(
                            "Daftar Sekarang",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Fungsi Hapus (Khusus Admin)
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Hapus Beasiswa?"),
            content: const Text("Data tidak bisa dikembalikan."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal"),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _dataService.deleteScholarship(id);
                  setState(() {}); // Refresh list
                },
                child: const Text("Hapus", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  // --- WIDGET ACTIVITY LOGS (Dari Redis) ---
  Widget _buildActivityLogs() {
    return FutureBuilder<List<Application>>(
      future: _dataService.getApplications(_userRole),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Belum ada riwayat lamaran"));
        }

        final apps = snapshot.data!.reversed.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: apps.length,
          itemBuilder: (context, index) {
            final app = apps[index];

            // 1. BERSIHKAN USERNAME
            String cleanUsername = app.userId.replaceFirst('user_', '');

            // 2. FORMAT TANGGAL & JAM (Sesuai Request)
            DateTime date = DateTime.parse("${app.createdAt}Z").toLocal();
            String dateStr = DateFormat('dd-MM-yyyy').format(date);
            String timeStr = DateFormat('HH:mm').format(date); // Contoh: 15:30

            // 3. WARNA STATUS
            Color statusColor = Colors.orange;
            if (app.status == 'Accepted') statusColor = Colors.green;
            if (app.status == 'Rejected') statusColor = Colors.red;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon Status
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      app.status == 'Accepted'
                          ? Icons.check
                          : app.status == 'Rejected'
                          ? Icons.close
                          : Icons.access_time,
                      color: statusColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Info Beasiswa
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                            ),
                            children: [
                              TextSpan(text: cleanUsername),
                              const TextSpan(text: " melamar beasiswa "),
                              TextSpan(text: app.scholarshipTitle),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),

                        // [TANGGAL & JAM]
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 12,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "$dateStr • $timeStr",
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Badge Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            app.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tombol Admin (Titik Tiga)
                  if (_userRole == 'admin')
                    PopupMenuButton<String>(
                      onSelected: (value) async {
                        await _dataService.updateApplicationStatus(
                          app.id,
                          value,
                        );
                        setState(() {});
                      },
                      itemBuilder:
                          (context) => [
                            const PopupMenuItem(
                              value: "Accepted",
                              child: Text(
                                "Terima",
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                            const PopupMenuItem(
                              value: "Rejected",
                              child: Text(
                                "Tolak",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- DIALOG POPUP APPLY ---
  void _showApplyDialog(BuildContext context, Scholarship item) {
    final gpaController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => Container(
            // Ganti context jadi ctx biar gak bingung
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              top: 24,
              left: 24,
              right: 24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Lamar ${item.title}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text("Masukkan IPK Terakhir kamu:"),
                const SizedBox(height: 16),
                TextField(
                  controller: gpaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "IPK (Contoh: 3.5)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (gpaController.text.isEmpty) return;

                      Navigator.pop(ctx); // Tutup dialog

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Sedang mengirim lamaran..."),
                        ),
                      );

                      // Panggil fungsi baru (Return-nya String, bukan Bool lagi)
                      String result = await _dataService.applyScholarship(
                        item.id,
                        item.title,
                        double.tryParse(gpaController.text) ?? 0.0,
                      );

                      if (!mounted) return;

                      // Cek Hasilnya
                      if (result == "OK") {
                        // SUKSES
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.green,
                            content: Text(
                              "Berhasil melamar! Cek tab Aktivitas.",
                            ),
                          ),
                        );
                        setState(() {}); // Refresh list
                      } else {
                        // GAGAL (Tampilkan pesan asli dari backend)
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red,
                            content: Text(result), // <--- INI DIA PESANNYA
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "KIRIM LAMARAN",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
    );
  }
}
