import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tugas/models/admin.dart';

class AdminService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Variabel NIM: 20240801121 -> N = 121 (atau 112 jika angka tengah digeser ke belakang)
  static const int nimN = 121;
  static const int nimAdminId = 792 + nimN; // 913

  // Mengambil seluruh data Admin
  Future<List<Admin>> getAdmins() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final admins = data.map((item) => Admin.fromJson(item)).toList();

      // Menyertakan data Admin dengan ID NIM (792 + N = 913) agar dapat diuji di daftar
      admins.insert(
        0,
        Admin(
          id: nimAdminId,
          name: 'Fahmi Hartanto (Admin NIM)',
          email: 'admin.$nimAdminId@esaunggul.ac.id',
          department: 'Teknik Informatika - System Admin',
        ),
      );

      return admins;
    } else {
      throw Exception('Gagal mengambil data Admin (Status: ${response.statusCode})');
    }
  }

  // Mengambil satu data Admin berdasarkan ID
  Future<Admin?> getAdmin(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$id'));

    if (response.statusCode == 200) {
      return Admin.fromJson(json.decode(response.body));
    }

    // Jika ID merupakan ID Admin berbasis NIM (913)
    if (id == nimAdminId) {
      return Admin(
        id: nimAdminId,
        name: 'Fahmi Hartanto (Admin NIM)',
        email: 'admin.$nimAdminId@esaunggul.ac.id',
        department: 'Teknik Informatika - System Admin',
      );
    }

    return null;
  }

  // Menghapus data Admin berdasarkan ID
  Future<bool> deleteAdmin(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/users/$id'));
    return response.statusCode == 200 || response.statusCode == 204;
  }
}