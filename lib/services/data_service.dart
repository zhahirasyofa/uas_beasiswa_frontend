import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/scholarship.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/application.dart';

class DataService {
  // 1. GET Beasiswa (Dari Service Golang)
  Future<List<Scholarship>> getScholarships() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/scholarship/scholarships');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Scholarship.fromJson(data)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error Get Scholarship: $e");
      return [];
    }
  }

  // 2. GET Log Aktivitas (Dari Service PHP Redis)
  Future<List<dynamic>> getLogs() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/notif/');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // PHP balikin: { "data": ["log1", "log2"] }
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // 3. POST Apply Beasiswa (Ke Service Python)
  // Sekaligus kirim Log ke PHP kalau sukses
  Future<String> applyScholarship(
    int scholarshipId,
    String title,
    double gpa,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    String username = prefs.getString('username') ?? "Unknown";
    String userId = "user_$username";

    final urlApp = Uri.parse('${ApiConfig.baseUrl}/application/applications');

    try {
      final response = await http.post(
        urlApp,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "user_id": userId,
          "scholarship_id": scholarshipId,
          "scholarship_title": title,
          "gpa": gpa,
          "cv_url": "https://linkedin.com/in/$username",
        }),
      );

      // JIKA SUKSES (200 OK)
      if (response.statusCode == 200) {
        // ... (Kode Kirim Log ke PHP biarin aja disini) ...
        final urlLog = Uri.parse('${ApiConfig.baseUrl}/notif/');
        try {
          await http.post(
            urlLog,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "message": "$username baru saja melamar: $title",
            }),
          );
        } catch (e) {
          print("Log error: $e");
        }

        return "OK"; // Kode rahasia kalau sukses
      }
      // JIKA GAGAL (400 Bad Request, dll)
      else {
        // Baca pesan error dari Python (FastAPI balikin error di key 'detail')
        try {
          final body = json.decode(response.body);
          // Ambil teks errornya
          return body['detail'] ?? "Gagal mengirim lamaran (Unknown)";
        } catch (e) {
          return "Terjadi kesalahan server (${response.statusCode})";
        }
      }
    } catch (e) {
      return "Koneksi Error: $e";
    }
  }

  // [KHUSUS ADMIN] Tambah Beasiswa Baru
  Future<bool> createScholarship(
    String title,
    String desc,
    int quota,
    int amount,
  ) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/scholarship/scholarships');

    print("--- MENCOBA TAMBAH DATA ---");
    print("URL: $url");
    print("Data: title=$title, quota=$quota, amount=$amount");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "title": title,
          "description": desc,
          "quota": quota,
          "amount": amount,
        }),
      );
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ ERROR KONEKSI/FLUTTER: $e");
      return false;
    }
  }

  // [KHUSUS ADMIN] Hapus Beasiswa
  Future<bool> deleteScholarship(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/scholarship/scholarships/$id');
    try {
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateScholarship(
    int id,
    String title,
    String desc,
    int quota,
    int amount,
  ) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/scholarship/scholarships/$id');
    try {
      final response = await http.put(
        // Perhatikan kita pakai PUT
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "title": title,
          "description": desc,
          "quota": quota,
          "amount": amount,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error Update: $e");
      return false;
    }
  }

  Future<List<Application>> getApplications(String role) async {
    final prefs = await SharedPreferences.getInstance();
    String username = prefs.getString('username') ?? "";
    String userId = "user_$username"; // Format ID kita: user_budi

    Uri url;
    // Kalau Admin -> Ambil SEMUA
    if (role == 'admin') {
      url = Uri.parse('${ApiConfig.baseUrl}/application/applications');
    }
    // Kalau Mahasiswa -> Ambil PUNYA SENDIRI
    else {
      url = Uri.parse(
        '${ApiConfig.baseUrl}/application/applications/user/$userId',
      );
    }

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Application.fromJson(data)).toList();
      }
      return [];
    } catch (e) {
      print("Error Get Applications: $e");
      return [];
    }
  }

  // [BARU] Update Status (Khusus Admin)
  Future<bool> updateApplicationStatus(int appId, String newStatus) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/application/applications/$appId/status',
    );
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"status": newStatus}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
