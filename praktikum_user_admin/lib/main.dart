import 'package:flutter/material.dart';
import 'package:tugas/models/user_models.dart';
import 'package:tugas/models/admin.dart';
import 'package:tugas/services/api_services.dart';
import 'package:tugas/services/admin_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum Model User & Admin',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  final AdminService _adminService = AdminService();

  List<User> _users = [];
  List<Admin> _admins = [];
  bool _isLoadingUser = true;
  bool _isLoadingAdmin = true;
  String _statusLog = 'Siap menjalankan operasi API.';

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadAdmins();
  }

  void _setLog(String message) {
    setState(() => _statusLog = message);
  }

  // ==================== OPERASI USER ====================

  Future<void> _loadUsers() async {
    setState(() => _isLoadingUser = true);
    try {
      final data = await _apiService.getUsers();
      setState(() {
        _users = data;
        _isLoadingUser = false;
      });
      _setLog('GET /users berhasil (${data.length} data User dimuat)');
    } catch (e) {
      setState(() => _isLoadingUser = false);
      _setLog('Error GET Users: $e');
    }
  }

  Future<void> _handleCreateNimUser() async {
    const int targetId = ApiService.nimUserId; // 1620
    final newUser = User(
      id: targetId,
      name: 'Fahmi Hartanto',
      email: 'fahmi.$targetId@student.esaunggul.ac.id',
      city: 'Bekasi',
    );

    try {
      final created = await _apiService.createUser(newUser);
      setState(() {
        _users.removeWhere((u) => u.id == targetId);
        _users.insert(0, created);
      });
      _setLog('POST /users berhasil -> User ID $targetId ditambahkan');
    } catch (e) {
      _setLog('Error POST User: $e');
    }
  }

  Future<void> _handlePutUser(User user) async {
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('PUT Update User (ID: ${user.id})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Baru'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email Baru'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan (PUT)'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final updated = await _apiService.updateUserPut(
          user.copyWith(
            name: nameController.text.trim(),
            email: emailController.text.trim(),
          ),
        );
        setState(() {
          final index = _users.indexWhere((u) => u.id == user.id);
          if (index != -1) _users[index] = updated;
        });
        _setLog('PUT /users/${user.id} berhasil -> Nama & Email diperbarui');
      } catch (e) {
        _setLog('Error PUT User: $e');
      }
    }
  }

  Future<void> _handlePatchUser(User user) async {
    try {
      final patched = await _apiService.updateUserPatch(user);
      setState(() {
        final index = _users.indexWhere((u) => u.id == user.id);
        if (index != -1) _users[index] = patched;
      });
      _setLog('PATCH /users/${user.id} berhasil -> "${patched.name}"');
    } catch (e) {
      _setLog('Error PATCH User: $e');
    }
  }

  Future<void> _handleDeleteUser(int id) async {
    try {
      final success = await _apiService.deleteUser(id);
      if (success) {
        setState(() => _users.removeWhere((u) => u.id == id));
        _setLog('DELETE /users/$id berhasil -> User dihapus');
      }
    } catch (e) {
      _setLog('Error DELETE User: $e');
    }
  }

  Future<void> _showUserDetailById(int id) async {
    User? user = _users.where((u) => u.id == id).firstOrNull;
    user ??= await _apiService.getUser(id);

    if (!mounted) return;
    _setLog('GET /users/$id -> ${user != null ? "Data ditemukan" : "Tidak ditemukan"}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Detail User (ID: $id)'),
        content: user == null
            ? Text('User dengan ID $id tidak ditemukan.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ID    : ${user.id}'),
                  Text('Nama  : ${user.name}'),
                  Text('Email : ${user.email}'),
                  Text('Kota  : ${user.city}'),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // ==================== OPERASI ADMIN ====================

  Future<void> _loadAdmins() async {
    setState(() => _isLoadingAdmin = true);
    try {
      final data = await _adminService.getAdmins();
      setState(() {
        _admins = data;
        _isLoadingAdmin = false;
      });
      _setLog('getAdmins() berhasil (${data.length} data Admin dimuat)');
    } catch (e) {
      setState(() => _isLoadingAdmin = false);
      _setLog('Error getAdmins(): $e');
    }
  }

  Future<void> _showAdminDetailById(int id) async {
    Admin? admin = _admins.where((a) => a.id == id).firstOrNull;
    admin ??= await _adminService.getAdmin(id);

    if (!mounted) return;
    _setLog('getAdmin($id) -> ${admin != null ? "Data ditemukan" : "Tidak ditemukan"}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Detail Admin (ID: $id)'),
        content: admin == null
            ? Text('Admin dengan ID $id tidak ditemukan.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ID         : ${admin.id}'),
                  Text('Nama       : ${admin.name}'),
                  Text('Email      : ${admin.email}'),
                  Text('Department : ${admin.department}'),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteAdmin(int id) async {
    try {
      final success = await _adminService.deleteAdmin(id);
      if (success) {
        setState(() => _admins.removeWhere((a) => a.id == id));
        _setLog('deleteAdmin($id) berhasil -> Admin ID $id dihapus');
      }
    } catch (e) {
      _setLog('Error deleteAdmin($id): $e');
    }
  }

  Future<void> _promptIdAction({required bool isAdmin, required bool isDelete}) async {
    final defaultId = isAdmin ? AdminService.nimAdminId : ApiService.nimUserId;
    final controller = TextEditingController(text: defaultId.toString());

    final id = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${isDelete ? "Hapus" : "Detail"} ${isAdmin ? "Admin" : "User"} by ID',
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Masukkan ID'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
            child: Text(isDelete ? 'Hapus' : 'Cari'),
          ),
        ],
      ),
    );

    if (id == null) return;
    if (isAdmin) {
      isDelete ? _handleDeleteAdmin(id) : _showAdminDetailById(id);
    } else {
      isDelete ? _handleDeleteUser(id) : _showUserDetailById(id);
    }
  }

  // ==================== BUILD UI ====================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen User & Admin'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Daftar User'),
              Tab(icon: Icon(Icons.admin_panel_settings), text: 'Daftar Admin'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Banner Status Operasi HTTP
            Container(
              width: double.infinity,
              color: Colors.indigo.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                'Status: $_statusLog',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.indigo.shade900,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildUserTab(),
                  _buildAdminTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: _handleCreateNimUser,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('POST User (${ApiService.nimUserId})'),
              ),
              OutlinedButton.icon(
                onPressed: () => _promptIdAction(isAdmin: false, isDelete: false),
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Detail by ID'),
              ),
              OutlinedButton.icon(
                onPressed: _loadUsers,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reload GET'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoadingUser
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '[ID: ${user.id}] ${user.name}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('Email: ${user.email}'),
                            Text('Kota: ${user.city}'),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              children: [
                                ActionChip(
                                  label: const Text('Detail'),
                                  onPressed: () => _showUserDetailById(user.id),
                                ),
                                ActionChip(
                                  label: const Text('PUT'),
                                  onPressed: () => _handlePutUser(user),
                                ),
                                ActionChip(
                                  label: const Text('PATCH (+Dev)'),
                                  onPressed: () => _handlePatchUser(user),
                                ),
                                ActionChip(
                                  label: const Text('DELETE'),
                                  backgroundColor: Colors.red.shade50,
                                  onPressed: () => _handleDeleteUser(user.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAdminTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => _handleDeleteAdmin(AdminService.nimAdminId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.delete_forever, size: 18),
                label: const Text('Hapus Admin NIM (${AdminService.nimAdminId})'),
              ),
              OutlinedButton.icon(
                onPressed: () => _promptIdAction(isAdmin: true, isDelete: false),
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Detail by ID'),
              ),
              OutlinedButton.icon(
                onPressed: () => _promptIdAction(isAdmin: true, isDelete: true),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus by ID'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoadingAdmin
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _admins.length,
                  itemBuilder: (context, index) {
                    final admin = _admins[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(admin.id.toString()),
                      ),
                      title: Text(
                        admin.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('${admin.email}\nDept: ${admin.department}'),
                      isThreeLine: true,
                      onTap: () => _showAdminDetailById(admin.id),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Hapus Admin',
                        onPressed: () => _handleDeleteAdmin(admin.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}