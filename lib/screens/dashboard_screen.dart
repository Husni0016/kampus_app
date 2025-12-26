import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'mahasiswa/form_mahasiswa.dart';
import 'dosen/form_dosen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabIndex = 0; 
  List<dynamic> _data = [];
  bool _loading = true;
  String _userName = "Admin";

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchData();
  }

  void _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = prefs.getString('user_name') ?? "Admin";
    });
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      // 2. ENDPOINT CAMPURAN KHUSUS HUSNI
      // Mahasiswa (0) -> 'mahasiswa' (Tunggal)
      // Dosen (1)     -> 'dosens' (Jamak)
      String endpoint = _tabIndex == 0 ? 'mahasiswa' : 'dosens'; 
      
      final res = await ApiService.getList(endpoint);
      if (!mounted) return;
      setState(() => _data = res);
    } catch (e) {
      if (e.toString().contains('401')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sesi habis."), backgroundColor: Colors.red));
        _handleLogout();
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => LoginScreen()), (route) => false);
  }

  void _deleteItem(int id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: Text("Hapus Data?", style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      // ENDPOINT CAMPURAN DISINI JUGA
      String endpoint = _tabIndex == 0 ? 'mahasiswa' : 'dosens';
      
      bool success = await ApiService.deleteData(endpoint, id);
      if (success) {
        _fetchData();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Data dihapus")));
      }
    }
  }

  void _navigateToForm({Map? data}) async {
    Widget page = _tabIndex == 0 ? FormMahasiswa(data: data) : FormDosen(data: data);
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (result == true) _fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg,
        title: Text("Hi, $_userName", style: TextStyle(color: AppTheme.neonBlue)),
        actions: [IconButton(icon: Icon(Icons.logout, color: Colors.redAccent), onPressed: _handleLogout)],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            child: Row(children: [_buildTabButton("Mahasiswa", 0), SizedBox(width: 10), _buildTabButton("Dosen", 1)]),
          ),
          Expanded(
            child: _loading 
              ? Center(child: CircularProgressIndicator(color: AppTheme.neonBlue)) 
              : RefreshIndicator(
                  onRefresh: _fetchData,
                  child: _data.isEmpty 
                    ? ListView(children: [SizedBox(height: 100), Center(child: Text("Belum ada data", style: TextStyle(color: AppTheme.textGrey)))])
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _data.length,
                        itemBuilder: (c, i) => _buildCard(_data[i]),
                      ),
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _tabIndex == 0 ? AppTheme.neonBlue : AppTheme.neonPink,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () => _navigateToForm(),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    bool isActive = _tabIndex == index;
    Color color = index == 0 ? AppTheme.neonBlue : AppTheme.neonPink;
    return Expanded(
      child: GestureDetector(
        onTap: () { if(_tabIndex != index) { setState(() { _tabIndex = index; _data = []; _loading = true; }); _fetchData(); } },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: isActive ? color.withOpacity(0.2) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: isActive ? color : AppTheme.borderColor)),
          child: Center(child: Text(title, style: TextStyle(color: isActive ? color : AppTheme.textGrey, fontWeight: FontWeight.bold))),
        ),
      ),
    );
  }

  Widget _buildCard(Map item) {
    bool isMhs = _tabIndex == 0;
    String title = isMhs ? (item['nama'] ?? '-') : (item['nama_lengkap'] ?? '-');
    String subtitle = isMhs ? (item['nim'] ?? '-') : (item['nidn'] ?? item['nip'] ?? '-');
    String initial = title.isNotEmpty ? title[0].toUpperCase() : "?";

    // --- MODIFIKASI: AMBIL KEY 'nama' UNTUK PRODI ---
    String prodiName = "-";
    if (item['program_studi'] != null) {
      prodiName = item['program_studi']['nama'] ?? "-"; // Pakai 'nama'
    }
    // ------------------------------------------------

    return Card(
      color: AppTheme.cardBg, margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: (isMhs ? AppTheme.neonBlue : AppTheme.neonPink).withOpacity(0.2), child: Text(initial, style: TextStyle(color: Colors.white))),
        title: Text(title, style: TextStyle(color: Colors.white)), 
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle.toString(), style: TextStyle(color: AppTheme.textGrey)),
            SizedBox(height: 4),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4)),
              child: Text(prodiName, style: TextStyle(color: AppTheme.neonBlue, fontSize: 10)),
            )
          ],
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: Icon(Icons.edit, color: Colors.amber), onPressed: () => _navigateToForm(data: item)),
          IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteItem(item['id'])),
        ]),
      ),
    );
  }
}