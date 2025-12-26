import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class FormMahasiswa extends StatefulWidget {
  final Map? data;
  FormMahasiswa({this.data});
  @override _FormMahasiswaState createState() => _FormMahasiswaState();
}

class _FormMahasiswaState extends State<FormMahasiswa> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  List<dynamic> _prodiList = [];
  bool _loading = false;

  @override void initState() {
    super.initState();
    _fetchProdi();
    if (widget.data != null) {
      _formData.addAll(Map<String, dynamic>.from(widget.data!));
      _formData['jenis_kelamin'] = (_formData['jenis_kelamin'].toString() == '1') ? '1' : '0';
    } else {
      _formData['jenis_kelamin'] = '1';
    }
  }

  void _fetchProdi() async {
    try {
      final res = await ApiService.getList('program-studis');
      if (mounted) setState(() => _prodiList = res);
    } catch (e) {}
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _loading = true);
    
    // SAVE KE 'mahasiswa' (TUNGGAL)
    bool success = await ApiService.saveData('mahasiswa', _formData, id: widget.data?['id']);
    
    setState(() => _loading = false);
    if (success && mounted) Navigator.pop(context, true);
    else if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal Simpan.")));
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(backgroundColor: AppTheme.cardBg, title: Text("Form Mahasiswa", style: TextStyle(color: Colors.white)), iconTheme: IconThemeData(color: Colors.white)),
      body: SingleChildScrollView(padding: EdgeInsets.all(20), child: Form(key: _formKey, child: Column(children: [
        _buildInput("NIM", "nim", type: TextInputType.number),
        _buildInput("Nama", "nama"),
        _buildDropdownProdi(),
        _buildDropdownGender(),
        _buildInput("Email", "email", type: TextInputType.emailAddress),
        _buildInput("No HP", "nomor_hp", type: TextInputType.phone),
        Row(children: [Expanded(child: _buildInput("Tempat Lahir", "tempat_lahir")), SizedBox(width: 10), Expanded(child: _buildDateInput("Tgl Lahir", "tanggal_lahir"))]),
        SizedBox(height: 20),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonBlue), onPressed: _loading ? null : _save, child: _loading ? CircularProgressIndicator(color: Colors.white) : Text("SIMPAN", style: TextStyle(color: Colors.white))))
      ]))),
    );
  }

  Widget _buildInput(String l, String k, {TextInputType type = TextInputType.text}) {
    return Padding(padding: EdgeInsets.only(bottom: 16), child: TextFormField(initialValue: _formData[k]?.toString(), style: TextStyle(color: Colors.white), decoration: AppTheme.inputDecoration(l), keyboardType: type, onSaved: (v) => _formData[k] = v, validator: (v) => v!.isEmpty ? "Wajib" : null));
  }
  Widget _buildDateInput(String l, String k) {
    TextEditingController c = TextEditingController(text: _formData[k]?.toString());
    return Padding(padding: EdgeInsets.only(bottom: 16), child: TextFormField(controller: c, readOnly: true, style: TextStyle(color: Colors.white), decoration: AppTheme.inputDecoration(l).copyWith(suffixIcon: Icon(Icons.calendar_today, color: Colors.grey)), onTap: () async { DateTime? p = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(1980), lastDate: DateTime.now(), builder: (c, ch) => Theme(data: ThemeData.dark(), child: ch!)); if (p != null) { String f = "${p.year}-${p.month.toString().padLeft(2,'0')}-${p.day.toString().padLeft(2,'0')}"; setState(() { c.text = f; _formData[k] = f; }); } }, onSaved: (v) => _formData[k] = v, validator: (v) => v!.isEmpty ? "Wajib" : null));
  }
  
  // --- MODIFIKASI: PAKAI KEY 'nama' ---
  Widget _buildDropdownProdi() {
    var val = _formData['program_studi_id'];
    if (_prodiList.isNotEmpty && !_prodiList.any((e) => e['id'] == val)) val = null;
    return Padding(padding: EdgeInsets.only(bottom: 16), child: DropdownButtonFormField(value: val, dropdownColor: AppTheme.cardBg, style: TextStyle(color: Colors.white), decoration: AppTheme.inputDecoration("Prodi"), items: _prodiList.map((e) => DropdownMenuItem(child: Text(e['nama'].toString()), value: e['id'])).toList(), onChanged: (v) => setState(() => _formData['program_studi_id'] = v), onSaved: (v) => _formData['program_studi_id'] = v));
  }
  
  Widget _buildDropdownGender() {
    return Padding(padding: EdgeInsets.only(bottom: 16), child: DropdownButtonFormField(value: _formData['jenis_kelamin'], dropdownColor: AppTheme.cardBg, style: TextStyle(color: Colors.white), decoration: AppTheme.inputDecoration("Gender"), items: [DropdownMenuItem(child: Text("Laki-laki"), value: "1"), DropdownMenuItem(child: Text("Perempuan"), value: "0")], onChanged: (v) => setState(() => _formData['jenis_kelamin'] = v), onSaved: (v) => _formData['jenis_kelamin'] = v));
  }
}