import 'package:flutter/material.dart';
import '../models/scholarship.dart';
import '../services/data_service.dart';

class AddScholarshipScreen extends StatefulWidget {
  // Kita terima parameter optional. Kalau null = Mode Tambah. Kalau ada isi = Mode Edit.
  final Scholarship? scholarship;

  const AddScholarshipScreen({super.key, this.scholarship});

  @override
  State<AddScholarshipScreen> createState() => _AddScholarshipScreenState();
}

class _AddScholarshipScreenState extends State<AddScholarshipScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _quotaController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    // Cek apakah ini mode edit?
    if (widget.scholarship != null) {
      _isEditMode = true;
      _titleController.text = widget.scholarship!.title;
      _descController.text = widget.scholarship!.description;
      _quotaController.text = widget.scholarship!.quota.toString();
      _amountController.text = widget.scholarship!.amount.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditMode ? "Edit Beasiswa" : "Tambah Beasiswa",
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Detail Informasi",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Input Judul
            _buildModernInput(_titleController, "Judul Beasiswa", Icons.title),
            const SizedBox(height: 16),

            // Input Deskripsi (Multiline)
            _buildModernInput(
              _descController,
              "Deskripsi",
              Icons.description,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildModernInput(
                    _quotaController,
                    "Kuota",
                    Icons.people,
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernInput(
                    _amountController,
                    "Nominal (Rp)",
                    Icons.monetization_on,
                    isNumber: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                  shadowColor: Colors.blueAccent.withOpacity(0.4),
                ),
                onPressed: _isLoading ? null : _saveData,
                child:
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                          _isEditMode ? "UPDATE DATA" : "SIMPAN DATA",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi Helper buat bikin Input Field cantik
  Widget _buildModernInput(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
        ),
      ),
    );
  }

  void _saveData() async {
    setState(() => _isLoading = true);

    bool success;
    if (_isEditMode) {
      // Panggil API Update
      success = await DataService().updateScholarship(
        widget.scholarship!.id, // ID Beasiswa
        _titleController.text,
        _descController.text,
        int.tryParse(_quotaController.text) ?? 0,
        int.tryParse(_amountController.text) ?? 0,
      );
    } else {
      // Panggil API Create
      success = await DataService().createScholarship(
        _titleController.text,
        _descController.text,
        int.tryParse(_quotaController.text) ?? 0,
        int.tryParse(_amountController.text) ?? 0,
      );
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Data berhasil disimpan!"),
        ),
      );
      Navigator.pop(context, true); // Balik ke Home bawa sinyal refresh
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("Gagal menyimpan data"),
        ),
      );
    }
  }
}
