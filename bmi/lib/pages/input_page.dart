import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();

  String _selectedGender = 'Laki-laki';
  double? _bmiResult;
  String _kategoriBMI = "";

  void _hitungBMI() {
    if (_formKey.currentState!.validate()) {
      try {
        // Menggunakan double.tryParse untuk keamanan ekstra
        final double? berat = double.tryParse(_weightController.text);
        final double? tinggi = double.tryParse(_heightController.text);
        final int? umur = int.tryParse(_ageController.text);

        if (berat == null || tinggi == null || umur == null) {
          throw const FormatException("Input tidak valid");
        }

        final double tinggiMeter = tinggi / 100;
        
        setState(() {
          _bmiResult = berat / (tinggiMeter * tinggiMeter);
          
          if (_bmiResult! < 18.5) {
            _kategoriBMI = 'Kurus';
          } else if (_bmiResult! < 25.0) {
            _kategoriBMI = 'Normal';
          } else if (_bmiResult! < 30.0) {
            _kategoriBMI = 'Overweight';
          } else {
            _kategoriBMI = "Obesitas";
          }
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Format angka tidak valid!")),
        );
      } finally {
        FocusScope.of(context).unfocus();
      }
    }
  }

  String _getKategoriUmur(int umur) {
    if (umur <= 5) return "Balita";
    if (umur <= 11) return "Anak-anak";
    if (umur <= 25) return "Remaja";
    if (umur <= 45) return "Dewasa";
    return "Lansia";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: const Text("Kalkulator BMI")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Mohon isi nama' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Umur (Tahun)',
                  prefixIcon: const Icon(Icons.cake),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Mohon isi umur' : null,
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Berat (kg)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Isi' : null,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Tinggi (cm)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Isi' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Text('Jenis Kelamin', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text("L"),
                      value: "Laki-laki",
                      groupValue: _selectedGender,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (v) => setState(() => _selectedGender = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text("P"),
                      value: "Perempuan",
                      groupValue: _selectedGender,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (v) => setState(() => _selectedGender = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _hitungBMI,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("HITUNG SEKARANG", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              if (_bmiResult != null) ...[
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Hasil Analisis ${_nameController.text}",
                        style: TextStyle(fontSize: 18, color: Colors.blue.shade900, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Kategori: ${_getKategoriUmur(int.tryParse(_ageController.text) ?? 0)}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const Divider(height: 30),
                      Text(
                        _bmiResult!.toStringAsFixed(1),
                        style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                      ),
                      Text(
                        _kategoriBMI.toUpperCase(),
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue.shade400),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Berdasarkan tinggi dan berat badan Anda, kondisi fisik Anda termasuk kategori $_kategoriBMI.",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _bmiResult = null;
                      _nameController.clear();
                      _ageController.clear();
                      _weightController.clear();
                      _heightController.clear();
                    });
                  },
                  child: const Text("Bersihkan Data", style: TextStyle(color: Colors.red)),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}