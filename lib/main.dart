import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const AbsensiApp());
}

class AbsensiApp extends StatelessWidget {
  const AbsensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Absensi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AbsensiForm(),
    );
  }
}

class AbsensiForm extends StatefulWidget {
  const AbsensiForm({super.key});

  @override
  State<AbsensiForm> createState() => _AbsensiFormState();
}

class _AbsensiFormState extends State<AbsensiForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _nim = TextEditingController();
  final TextEditingController _kelas = TextEditingController();
  final TextEditingController _device = TextEditingController();

  String? jenisKelamin;
  bool isLoading = false;

  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate() || jenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi semua data terlebih dahulu")),
      );
      return;
    }

    setState(() => isLoading = true);

    final url = Uri.parse(
      "https://absensi-mobile.primakarauniversity.ac.id/api/absensi",
    );

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nama": _nama.text,
        "nim": _nim.text,
        "kelas": _kelas.text,
        "jenis_kelamin": jenisKelamin,
        "device": _device.text,
      }),
    );

    setState(() => isLoading = false);

    final result = jsonDecode(response.body);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(result['status'] == 'success' ? 'Success' : 'Error'),
        content: Text(result['message'].toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (result["status"] == "success") {
      _nama.clear();
      _nim.clear();
      _kelas.clear();
      _device.clear();
      setState(() => jenisKelamin = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Form Absensi"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildInputField(_nama, "Nama", Icons.person),
              _buildInputField(_nim, "NIM", Icons.badge),
              _buildInputField(_kelas, "Kelas", Icons.school),

              const SizedBox(height: 20),
              const Text(
                "Jenis Kelamin",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              _buildRadio("Laki-laki"),
              _buildRadio("Perempuan"),

              _buildInputField(
                _device,
                "Device (contoh: Android)",
                Icons.phone_android,
              ),

              const SizedBox(height: 30),

              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: submitForm,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Kirim Absensi",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: (value) => value!.isEmpty ? "$label wajib diisi" : null,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.blue),
          labelText: label,
          filled: true,
          fillColor: Colors.blue.withOpacity(0.05),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Widget _buildRadio(String value) {
    return RadioListTile(
      title: Text(value),
      value: value,
      activeColor: Colors.blue,
      groupValue: jenisKelamin,
      onChanged: (selected) => setState(() => jenisKelamin = selected),
    );
  }
}
