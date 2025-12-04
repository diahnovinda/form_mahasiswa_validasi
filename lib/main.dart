import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Mahasiswa Validasi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const FormMahasiswaPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FormMahasiswaPage extends StatefulWidget {
  const FormMahasiswaPage({Key? key}) : super(key: key);

  @override
  State<FormMahasiswaPage> createState() => _FormMahasiswaPageState();
}

class _FormMahasiswaPageState extends State<FormMahasiswaPage> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nomorHPController = TextEditingController();

  // Data form
  String? _selectedJurusan;
  double _semester = 1;
  final Map<String, bool> _hobi = {
    'Membaca': false,
    'Olahraga': false,
    'Musik': false,
    'Gaming': false,
  };
  bool _persetujuan = false;

  final List<String> _jurusanList = [
    'Teknik Informatika',
    'Sistem Informasi',
    'Teknik Elektro',
    'Teknik Mesin',
    'Manajemen',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _nomorHPController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _currentStep = 0;
      _formKey.currentState?.reset();
      _namaController.clear();
      _emailController.clear();
      _nomorHPController.clear();
      _selectedJurusan = null;
      _semester = 1;
      _hobi.updateAll((key, value) => false);
      _persetujuan = false;
    });
  }

  String? _validateNama(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    if (value.length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validateNomorHP(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor HP tidak boleh kosong';
    }
    if (value.length < 10 || value.length > 13) {
      return 'Nomor HP harus 10-13 digit';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Nomor HP hanya boleh angka';
    }
    return null;
  }

  String? _validateJurusan(String? value) {
    if (value == null || value.isEmpty) {
      return 'Silakan pilih jurusan';
    }
    return null;
  }

  bool _validateHobi() {
    return _hobi.values.any((selected) => selected);
  }

  bool _validatePersetujuan() {
    return _persetujuan;
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_validateHobi()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal 1 hobi'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _currentStep = 1;
        });
        return;
      }

      if (!_validatePersetujuan()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anda harus menyetujui syarat dan ketentuan'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _currentStep = 2;
        });
        return;
      }

      // Data berhasil divalidasi
      final selectedHobi = _hobi.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Data Mahasiswa'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Nama: ${_namaController.text}'),
                Text('Email: ${_emailController.text}'),
                Text('Nomor HP: ${_nomorHPController.text}'),
                Text('Jurusan: $_selectedJurusan'),
                Text('Semester: ${_semester.toInt()}'),
                Text('Hobi: ${selectedHobi.join(", ")}'),
                Text('Persetujuan: ${_persetujuan ? "Ya" : "Tidak"}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Mahasiswa Validasi'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          type: StepperType.horizontal,
          currentStep: _currentStep,
          onStepContinue: () {
            final isLastStep = _currentStep == 2;
            if (_formKey.currentState!.validate()) {
              if (isLastStep) {
                _submitForm();
              } else {
                if (_currentStep == 0 && _selectedJurusan == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Silakan pilih jurusan'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                setState(() {
                  _currentStep++;
                });
              }
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() {
                _currentStep--;
              });
            }
          },
          onStepTapped: (step) {
            setState(() {
              _currentStep = step;
            });
          },
          steps: [
            Step(
              title: const Text('Data Diri'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: _validateNama,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nomorHPController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: _validateNomorHP,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedJurusan,
                    decoration: const InputDecoration(
                      labelText: 'Jurusan',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.school),
                    ),
                    items: _jurusanList.map((jurusan) {
                      return DropdownMenuItem(
                        value: jurusan,
                        child: Text(jurusan),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedJurusan = value;
                      });
                    },
                    validator: _validateJurusan,
                  ),
                ],
              ),
            ),
            Step(
              title: const Text('Akademik'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Semester',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _semester,
                    min: 1,
                    max: 8,
                    divisions: 7,
                    label: 'Semester ${_semester.toInt()}',
                    onChanged: (value) {
                      setState(() {
                        _semester = value;
                      });
                    },
                  ),
                  Text(
                    'Semester: ${_semester.toInt()}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Hobi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  ..._hobi.keys.map((key) {
                    return CheckboxListTile(
                      title: Text(key),
                      value: _hobi[key],
                      onChanged: (value) {
                        setState(() {
                          _hobi[key] = value!;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    );
                  }).toList(),
                ],
              ),
            ),
            Step(
              title: const Text('Konfirmasi'),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ringkasan Data',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(),
                          Text('Nama: ${_namaController.text}'),
                          Text('Email: ${_emailController.text}'),
                          Text('Nomor HP: ${_nomorHPController.text}'),
                          Text('Jurusan: $_selectedJurusan'),
                          Text('Semester: ${_semester.toInt()}'),
                          Text('Hobi: ${_hobi.entries.where((e) => e.value).map((e) => e.key).join(", ")}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: const Text('Saya menyetujui syarat dan ketentuan'),
                    value: _persetujuan,
                    onChanged: (value) {
                      setState(() {
                        _persetujuan = value;
                      });
                    },
                    secondary: const Icon(Icons.check_circle_outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
