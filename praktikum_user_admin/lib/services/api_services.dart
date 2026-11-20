import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tugas/models/user_models.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Variabel NIM: 20240801121 -> N = 121 (atau 112 jika angka tengah digeser ke belakang)
  static const int nimN = 121;
  static const int nimUserId = 1499 + nimN; // 1620

  // GET: Mengambil seluruh daftar User
  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => User.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil data User (Status: ${response.statusCode})');
    }
  }

  // GET by ID: Mengambil detail satu User berdasarkan ID
  Future<User?> getUser(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$id'));

    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    }
    return null;
  }

  // POST: Menambahkan User baru berdasarkan ID dari NIM (1620)
  Future<User> createUser(User newUser) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({
        'id': newUser.id,
        'name': newUser.name,
        'email': newUser.email,
        'address': {'city': newUser.city},
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> resData = json.decode(response.body);
      return User(
        id: newUser.id, // Memastikan ID tetap sesuai NIM (1620)
        name: resData['name'] ?? newUser.name,
        email: resData['email'] ?? newUser.email,
        city: newUser.city,
      );
    } else {
      throw Exception('Gagal menambahkan User (Status: ${response.statusCode})');
    }
  }

  // PUT: Memperbarui nama dan email User
  Future<User> updateUserPut(User user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/${user.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'address': {'city': user.city},
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> resData = json.decode(response.body);
      return user.copyWith(
        name: resData['name'] ?? user.name,
        email: resData['email'] ?? user.email,
      );
    } else if (user.id > 10 && response.statusCode == 500) {
      // Penanganan khusus JSONPlaceholder untuk ID custom > 10
      return user;
    } else {
      throw Exception('Gagal memperbarui User via PUT (Status: ${response.statusCode})');
    }
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks "- Flutter Developer"
  Future<User> updateUserPatch(User user) async {
    const suffix = ' - Flutter Developer';
    final updatedName = user.name.endsWith(suffix)
        ? user.name
        : '${user.name}$suffix';

    final response = await http.patch(
      Uri.parse('$baseUrl/users/${user.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({'name': updatedName}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> resData = json.decode(response.body);
      return user.copyWith(
        name: resData['name'] ?? updatedName,
      );
    } else {
      throw Exception('Gagal memperbarui User via PATCH (Status: ${response.statusCode})');
    }
  }

  // DELETE: Menghapus User berdasarkan ID
  Future<bool> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/users/$id'));
    return response.statusCode == 200 || response.statusCode == 204;
  }
}