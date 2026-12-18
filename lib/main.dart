
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'views/jadwal_view.dart';
// ======================================================
// ALAMAT API
// ======================================================

const String alamatApiMahasiswa =
    'http://10.0.2.2:8000/api/mahasiswa';

const String alamatApiMataKuliah =
    'http://10.0.2.2:8000/api/mata-kuliah';

const String alamatApiNilai =
    'http://10.0.2.2:8000/api/nilai';

const String alamatApiJadwalKuliah =
    'http://10.0.2.2:8000/api/jadwal-kuliah';

void main() {
  runApp(const AplikasiAkademik());
}

// ======================================================
// APLIKASI UTAMA
// ======================================================

class AplikasiAkademik extends StatelessWidget {
  const AplikasiAkademik({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Akademik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const HalamanUtama(),
    );
  }
}

// ======================================================
// HALAMAN UTAMA
// ======================================================

class HalamanUtama extends StatelessWidget {
  const HalamanUtama({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = [
      {'judul': 'Profil Mahasiswa', 'ikon': Icons.people},
      {'judul': 'Mata Kuliah', 'ikon': Icons.menu_book},
      {'judul': 'Nilai', 'ikon': Icons.grade},
      {'judul': 'Jadwal Kuliah', 'ikon': Icons.calendar_month},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Akademik'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: menu.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final item = menu[index];

            return Card(
              elevation: 3,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HalamanDetail(
                        judul: item['judul'] as String,
                      ),
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['ikon'] as IconData,
                      size: 45,
                      color: Colors.indigo,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item['judul'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ======================================================
// HALAMAN DETAIL MENU
// ======================================================

class HalamanDetail extends StatelessWidget {
  final String judul;

  const HalamanDetail({super.key, required this.judul});

  @override
  Widget build(BuildContext context) {
    Widget halaman;
    String label;
    IconData ikon;
    Widget tujuan;

    if (judul == 'Profil Mahasiswa') {
      halaman = const Text(
        'Silakan buka data profil mahasiswa.',
        style: TextStyle(fontSize: 16),
      );
      label = 'Data Mahasiswa';
      ikon = Icons.people;
      tujuan = const ProfilMahasiswaApi();
    } else if (judul == 'Mata Kuliah') {
      halaman = const Text(
        'Silakan buka data mata kuliah.',
        style: TextStyle(fontSize: 16),
      );
      label = 'Data Mata Kuliah';
      ikon = Icons.menu_book;
      tujuan = const MataKuliahApi();
    } else if (judul == 'Nilai') {
      halaman = const Text(
        'Silakan buka data nilai mahasiswa.',
        style: TextStyle(fontSize: 16),
      );
      label = 'Data Nilai';
      ikon = Icons.grade;
      tujuan = const NilaiApi();
    } else {
      halaman = const Text(
        'Silakan buka data jadwal kuliah.',
        style: TextStyle(fontSize: 16),
      );
      label = 'Data Jadwal Kuliah';
      ikon = Icons.calendar_month;
      tujuan = const JadwalPage();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(judul),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(child: halaman),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => tujuan),
          );
        },
        icon: Icon(ikon),
        label: Text(label),
      ),
    );
  }
}

// ======================================================
// FUNGSI BANTU API
// ======================================================

List<dynamic> ambilDaftarData(dynamic hasil) {
  if (hasil is List) return hasil;

  if (hasil is Map) {
    if (hasil['data'] is List) {
      return hasil['data'];
    }

    if (hasil['data'] is Map) {
      return [hasil['data']];
    }
  }

  throw Exception('Format data dari server tidak sesuai.');
}

String pesanError(http.Response response) {
  try {
    final hasil = jsonDecode(response.body);

    if (hasil is Map && hasil['message'] != null) {
      return hasil['message'].toString();
    }
  } catch (_) {}

  return response.body;
}

Map<String, String> headerJson() {
  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}

Future<bool?> konfirmasiHapus(
  BuildContext context,
  String judul,
) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: const Text(
        'Apakah kamu yakin ingin menghapus data ini?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
}

Widget kolomForm(
  String label,
  TextEditingController controller, {
  TextInputType keyboard = TextInputType.text,
  String? Function(String?)? validator,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    ),
  );
}

String? wajibDiisi(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Bagian ini wajib diisi';
  }
  return null;
}

// ======================================================
// API MAHASISWA
// ======================================================

Future<List<dynamic>> ambilDataMahasiswa() async {
  final response = await http.get(
    Uri.parse(alamatApiMahasiswa),
    headers: headerJson(),
  );

  if (response.statusCode == 200) {
    return ambilDaftarData(jsonDecode(response.body));
  }

  throw Exception(pesanError(response));
}

Future<http.Response> tambahDataMahasiswa(
  Map<String, dynamic> data,
) {
  return http.post(
    Uri.parse(alamatApiMahasiswa),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> ubahDataMahasiswa(
  int id,
  Map<String, dynamic> data,
) {
  return http.put(
    Uri.parse('$alamatApiMahasiswa/$id'),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> hapusDataMahasiswa(int id) {
  return http.delete(
    Uri.parse('$alamatApiMahasiswa/$id'),
    headers: headerJson(),
  );
}

// ======================================================
// API MATA KULIAH
// ======================================================

Future<List<dynamic>> ambilDataMataKuliah() async {
  final response = await http.get(
    Uri.parse(alamatApiMataKuliah),
    headers: headerJson(),
  );

  if (response.statusCode == 200) {
    return ambilDaftarData(jsonDecode(response.body));
  }

  throw Exception(pesanError(response));
}

Future<http.Response> tambahDataMataKuliah(
  Map<String, dynamic> data,
) {
  return http.post(
    Uri.parse(alamatApiMataKuliah),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> ubahDataMataKuliah(
  int id,
  Map<String, dynamic> data,
) {
  return http.put(
    Uri.parse('$alamatApiMataKuliah/$id'),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> hapusDataMataKuliah(int id) {
  return http.delete(
    Uri.parse('$alamatApiMataKuliah/$id'),
    headers: headerJson(),
  );
}

// ======================================================
// API NILAI
// ======================================================

Future<List<dynamic>> ambilDataNilai() async {
  final response = await http.get(
    Uri.parse(alamatApiNilai),
    headers: headerJson(),
  );

  if (response.statusCode == 200) {
    return ambilDaftarData(jsonDecode(response.body));
  }

  throw Exception(pesanError(response));
}

Future<http.Response> tambahDataNilai(
  Map<String, dynamic> data,
) {
  return http.post(
    Uri.parse(alamatApiNilai),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> ubahDataNilai(
  int id,
  Map<String, dynamic> data,
) {
  return http.put(
    Uri.parse('$alamatApiNilai/$id'),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> hapusDataNilai(int id) {
  return http.delete(
    Uri.parse('$alamatApiNilai/$id'),
    headers: headerJson(),
  );
}

// ======================================================
// API JADWAL KULIAH
// ======================================================

Future<List<dynamic>> ambilDataJadwalKuliah() async {
  final response = await http.get(
    Uri.parse(alamatApiJadwalKuliah),
    headers: headerJson(),
  );

  if (response.statusCode == 200) {
    return ambilDaftarData(jsonDecode(response.body));
  }

  throw Exception(pesanError(response));
}

Future<http.Response> tambahDataJadwalKuliah(
  Map<String, dynamic> data,
) {
  return http.post(
    Uri.parse(alamatApiJadwalKuliah),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> ubahDataJadwalKuliah(
  int id,
  Map<String, dynamic> data,
) {
  return http.put(
    Uri.parse('$alamatApiJadwalKuliah/$id'),
    headers: headerJson(),
    body: jsonEncode(data),
  );
}

Future<http.Response> hapusDataJadwalKuliah(int id) {
  return http.delete(
    Uri.parse('$alamatApiJadwalKuliah/$id'),
    headers: headerJson(),
  );
}

// ======================================================
// HALAMAN PROFIL MAHASISWA
// ======================================================

class ProfilMahasiswaApi extends StatefulWidget {
  const ProfilMahasiswaApi({super.key});

  @override
  State<ProfilMahasiswaApi> createState() =>
      _ProfilMahasiswaApiState();
}

class _ProfilMahasiswaApiState extends State<ProfilMahasiswaApi> {
  late Future<List<dynamic>> dataMahasiswa;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  void muatData() {
    dataMahasiswa = ambilDataMahasiswa();
  }

  void tampilPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> bukaForm([dynamic mahasiswa]) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMahasiswa(mahasiswa: mahasiswa),
      ),
    );

    if (hasil == true && mounted) {
      setState(muatData);
    }
  }

  Future<void> hapusMahasiswa(dynamic mahasiswa) async {
    final id = int.tryParse(mahasiswa['id'].toString());

    if (id == null) {
      tampilPesan('ID mahasiswa tidak valid.');
      return;
    }

    final yakin = await konfirmasiHapus(
      context,
      'Hapus Mahasiswa',
    );

    if (yakin != true || !mounted) return;

    try {
      final response = await hapusDataMahasiswa(id);

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        setState(muatData);
        tampilPesan('Data mahasiswa berhasil dihapus.');
      } else {
        tampilPesan(pesanError(response));
      }
    } catch (e) {
      tampilPesan('Terjadi kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => setState(muatData),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: dataMahasiswa,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal mengambil data:\n${snapshot.error}',
              ),
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada data mahasiswa.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final m = daftar[index];

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(m['nama']?.toString() ?? '-'),
                  subtitle: Text(
                    'NPM: ${m['npm'] ?? '-'}\n'
                    'Email: ${m['email'] ?? '-'}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (pilihan) {
                      if (pilihan == 'edit') bukaForm(m);
                      if (pilihan == 'hapus') hapusMahasiswa(m);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'hapus',
                        child: Text('Hapus'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mahasiswa'),
      ),
    );
  }
}

// ======================================================
// FORM MAHASISWA
// ======================================================

class FormMahasiswa extends StatefulWidget {
  final dynamic mahasiswa;

  const FormMahasiswa({super.key, this.mahasiswa});

  @override
  State<FormMahasiswa> createState() => _FormMahasiswaState();
}

class _FormMahasiswaState extends State<FormMahasiswa> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController npm;
  late final TextEditingController nama;
  late final TextEditingController tempatLahir;
  late final TextEditingController tanggalLahir;
  late final TextEditingController alamat;
  late final TextEditingController telp;
  late final TextEditingController email;

  String sex = 'L';
  bool sedangMenyimpan = false;

  bool get sedangEdit => widget.mahasiswa != null;

  @override
  void initState() {
    super.initState();

    final m = widget.mahasiswa;

    npm = TextEditingController(
      text: m?['npm']?.toString() ?? '',
    );
    nama = TextEditingController(
      text: m?['nama']?.toString() ?? '',
    );
    tempatLahir = TextEditingController(
      text: m?['tempat_lahir']?.toString() ?? '',
    );
    tanggalLahir = TextEditingController(
      text: m?['tanggal_lahir']?.toString() ?? '',
    );
    alamat = TextEditingController(
      text: m?['alamat']?.toString() ?? '',
    );
    telp = TextEditingController(
      text: m?['telp']?.toString() ?? '',
    );
    email = TextEditingController(
      text: m?['email']?.toString() ?? '',
    );

    sex = m?['sex']?.toString() ?? 'L';

    if (sex != 'L' && sex != 'P') {
      sex = 'L';
    }
  }

  @override
  void dispose() {
    npm.dispose();
    nama.dispose();
    tempatLahir.dispose();
    tanggalLahir.dispose();
    alamat.dispose();
    telp.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => sedangMenyimpan = true);

    final data = {
      'npm': npm.text.trim(),
      'nama': nama.text.trim(),
      'tempat_lahir': tempatLahir.text.trim(),
      'tanggal_lahir': tanggalLahir.text.trim(),
      'sex': sex,
      'alamat': alamat.text.trim(),
      'telp': telp.text.trim(),
      'email': email.text.trim(),
    };

    try {
      http.Response response;

      if (sedangEdit) {
        final id = int.parse(widget.mahasiswa['id'].toString());
        response = await ubahDataMahasiswa(id, data);
      } else {
        response = await tambahDataMahasiswa(data);
      }

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesanError(response))),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMenyimpan = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          sedangEdit ? 'Edit Mahasiswa' : 'Tambah Mahasiswa',
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              kolomForm('NPM', npm, validator: wajibDiisi),
              kolomForm('Nama', nama, validator: wajibDiisi),
              kolomForm('Tempat Lahir', tempatLahir),
              kolomForm('Tanggal Lahir (YYYY-MM-DD)', tanggalLahir),
              DropdownButtonFormField<String>(
                initialValue: sex,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'L',
                    child: Text('Laki-laki'),
                  ),
                  DropdownMenuItem(
                    value: 'P',
                    child: Text('Perempuan'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => sex = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              kolomForm('Alamat', alamat),
              kolomForm(
                'Nomor Telepon',
                telp,
                keyboard: TextInputType.phone,
              ),
              kolomForm(
                'Email',
                email,
                keyboard: TextInputType.emailAddress,
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: sedangMenyimpan ? null : simpan,
                  icon: const Icon(Icons.save),
                  label: Text(
                    sedangMenyimpan ? 'Menyimpan...' : 'Simpan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// HALAMAN MATA KULIAH
// ======================================================

class MataKuliahApi extends StatefulWidget {
  const MataKuliahApi({super.key});

  @override
  State<MataKuliahApi> createState() => _MataKuliahApiState();
}

class _MataKuliahApiState extends State<MataKuliahApi> {
  late Future<List<dynamic>> dataMataKuliah;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  void muatData() {
    dataMataKuliah = ambilDataMataKuliah();
  }

  void tampilPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> bukaForm([dynamic mataKuliah]) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMataKuliah(
          mataKuliah: mataKuliah,
        ),
      ),
    );

    if (hasil == true && mounted) {
      setState(muatData);
    }
  }

  Future<void> hapusMataKuliah(dynamic m) async {
    final id = int.tryParse(m['id'].toString());

    if (id == null) {
      tampilPesan('ID mata kuliah tidak valid.');
      return;
    }

    final yakin = await konfirmasiHapus(
      context,
      'Hapus Mata Kuliah',
    );

    if (yakin != true || !mounted) return;

    try {
      final response = await hapusDataMataKuliah(id);

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        setState(muatData);
        tampilPesan('Mata kuliah berhasil dihapus.');
      } else {
        tampilPesan(pesanError(response));
      }
    } catch (e) {
      tampilPesan('Terjadi kesalahan: $e');
    }
  }

  Future<void> generatePdf() async {
    try {
      tampilPesan('Sedang menyiapkan laporan PDF...');

      final daftar = await ambilDataMataKuliah();

      if (!mounted) return;

      if (daftar.isEmpty) {
        tampilPesan('Belum ada data mata kuliah untuk dicetak.');
        return;
      }

      final dokumen = pw.Document();

      dokumen.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) => [
            pw.Center(
              child: pw.Text(
                'LAPORAN DATA MATA KULIAH',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text('Aplikasi Akademik'),
            ),
            pw.SizedBox(height: 24),
            pw.Table(
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FixedColumnWidth(30),
                1: const pw.FixedColumnWidth(65),
                2: const pw.FlexColumnWidth(3),
                3: const pw.FixedColumnWidth(40),
                4: const pw.FixedColumnWidth(55),
              },
              children: [
                pw.TableRow(
                  repeat: true,
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.indigo100,
                  ),
                  children: [
                    'No',
                    'Kode MK',
                    'Nama Mata Kuliah',
                    'SKS',
                    'Semester',
                  ].map((judul) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        judul,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 9,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                ...List.generate(daftar.length, (index) {
                  final mataKuliah = daftar[index];
                  final isi = [
                    '${index + 1}',
                    '${mataKuliah['kode_mk'] ?? '-'}',
                    '${mataKuliah['nama_mk'] ?? '-'}',
                    '${mataKuliah['sks'] ?? '-'}',
                    '${mataKuliah['semester'] ?? '-'}',
                  ];

                  return pw.TableRow(
                    children: isi.map((teks) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          teks,
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Text('Jumlah data: ${daftar.length}'),
          ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => dokumen.save(),
      );
    } catch (e) {
      tampilPesan('Gagal membuat PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mata Kuliah'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Cetak laporan PDF',
            onPressed: generatePdf,
            icon: const Icon(Icons.picture_as_pdf),
          ),
          IconButton(
            tooltip: 'Muat ulang data',
            onPressed: () => setState(muatData),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: dataMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal mengambil data:\n${snapshot.error}',
              ),
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada data mata kuliah.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final m = daftar[index];

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.menu_book),
                  ),
                  title: Text(
                    m['nama_mk']?.toString() ?? '-',
                  ),
                  subtitle: Text(
                    'Kode: ${m['kode_mk'] ?? '-'}\n'
                    'SKS: ${m['sks'] ?? '-'} | '
                    'Semester: ${m['semester'] ?? '-'}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (pilihan) {
                      if (pilihan == 'edit') bukaForm(m);
                      if (pilihan == 'hapus') hapusMataKuliah(m);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'hapus',
                        child: Text('Hapus'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mata Kuliah'),
      ),
    );
  }
}

// ======================================================
// FORM MATA KULIAH
// ======================================================

class FormMataKuliah extends StatefulWidget {
  final dynamic mataKuliah;

  const FormMataKuliah({super.key, this.mataKuliah});

  @override
  State<FormMataKuliah> createState() => _FormMataKuliahState();
}

class _FormMataKuliahState extends State<FormMataKuliah> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController kode;
  late final TextEditingController nama;
  late final TextEditingController sks;
  late final TextEditingController semester;

  bool sedangMenyimpan = false;

  bool get sedangEdit => widget.mataKuliah != null;

  @override
  void initState() {
    super.initState();

    final m = widget.mataKuliah;

    kode = TextEditingController(
      text: m?['kode_mk']?.toString() ?? '',
    );
    nama = TextEditingController(
      text: m?['nama_mk']?.toString() ?? '',
    );
    sks = TextEditingController(
      text: m?['sks']?.toString() ?? '',
    );
    semester = TextEditingController(
      text: m?['semester']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    kode.dispose();
    nama.dispose();
    sks.dispose();
    semester.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => sedangMenyimpan = true);

    final data = {
      'kode_mk': kode.text.trim(),
      'nama_mk': nama.text.trim(),
      'sks': int.parse(sks.text.trim()),
      'semester': semester.text.trim(),
    };

    try {
      http.Response response;

      if (sedangEdit) {
        final id = int.parse(
          widget.mataKuliah['id'].toString(),
        );
        response = await ubahDataMataKuliah(id, data);
      } else {
        response = await tambahDataMataKuliah(data);
      }

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesanError(response))),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMenyimpan = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          sedangEdit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah',
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              kolomForm(
                'Kode Mata Kuliah',
                kode,
                validator: wajibDiisi,
              ),
              kolomForm(
                'Nama Mata Kuliah',
                nama,
                validator: wajibDiisi,
              ),
              kolomForm(
                'Jumlah SKS',
                sks,
                keyboard: TextInputType.number,
                validator: (value) {
                  final angka = int.tryParse(value ?? '');

                  if (angka == null || angka < 1 || angka > 6) {
                    return 'SKS harus berupa angka 1 sampai 6';
                  }

                  return null;
                },
              ),
              kolomForm('Semester', semester),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: sedangMenyimpan ? null : simpan,
                  icon: const Icon(Icons.save),
                  label: Text(
                    sedangMenyimpan ? 'Menyimpan...' : 'Simpan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// HALAMAN NILAI
// ======================================================

class NilaiApi extends StatefulWidget {
  const NilaiApi({super.key});

  @override
  State<NilaiApi> createState() => _NilaiApiState();
}

class _NilaiApiState extends State<NilaiApi> {
  late Future<List<dynamic>> dataNilai;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  void muatData() {
    dataNilai = ambilDataNilai();
  }

  void tampilPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> bukaForm([dynamic nilai]) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormNilai(nilai: nilai),
      ),
    );

    if (hasil == true && mounted) {
      setState(muatData);
    }
  }

  Future<void> hapusNilai(dynamic nilai) async {
    final id = int.tryParse(nilai['id'].toString());

    if (id == null) {
      tampilPesan('ID nilai tidak valid.');
      return;
    }

    final yakin = await konfirmasiHapus(context, 'Hapus Nilai');

    if (yakin != true || !mounted) return;

    try {
      final response = await hapusDataNilai(id);

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        setState(muatData);
        tampilPesan('Data nilai berhasil dihapus.');
      } else {
        tampilPesan(pesanError(response));
      }
    } catch (e) {
      tampilPesan('Terjadi kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Nilai'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => setState(muatData),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: dataNilai,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal mengambil data:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada data nilai.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final n = daftar[index];
              final mahasiswa = n['mahasiswa'];
              final mataKuliah =
                  n['mata_kuliah'] ?? n['mataKuliah'];

              final namaMahasiswa = mahasiswa is Map
                  ? mahasiswa['nama'] ?? '-'
                  : '-';

              final namaMk = mataKuliah is Map
                  ? mataKuliah['nama_mk'] ?? '-'
                  : '-';

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.grade),
                  ),
                  title: Text(namaMahasiswa.toString()),
                  subtitle: Text(
                    'Mata Kuliah: $namaMk\n'
                    'Tugas: ${n['nilai_tugas'] ?? '-'} | '
                    'UTS: ${n['nilai_uts'] ?? '-'} | '
                    'UAS: ${n['nilai_uas'] ?? '-'}\n'
                    'Nilai Akhir: ${n['nilai_akhir'] ?? '-'} '
                    '(${n['nilai_huruf'] ?? '-'})',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (pilihan) {
                      if (pilihan == 'edit') bukaForm(n);
                      if (pilihan == 'hapus') hapusNilai(n);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'hapus',
                        child: Text('Hapus'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Nilai'),
      ),
    );
  }
}

// ======================================================
// FORM TAMBAH DAN EDIT NILAI
// ======================================================

class FormNilai extends StatefulWidget {
  final dynamic nilai;

  const FormNilai({super.key, this.nilai});

  @override
  State<FormNilai> createState() => _FormNilaiState();
}

class _FormNilaiState extends State<FormNilai> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nilaiTugas;
  late final TextEditingController nilaiUts;
  late final TextEditingController nilaiUas;

  late Future<List<dynamic>> dataMahasiswa;
  late Future<List<dynamic>> dataMataKuliah;

  int? mahasiswaId;
  int? mataKuliahId;

  bool sedangMenyimpan = false;

  bool get sedangEdit => widget.nilai != null;

  @override
  void initState() {
    super.initState();

    nilaiTugas = TextEditingController(
      text: widget.nilai?['nilai_tugas']?.toString() ?? '',
    );

    nilaiUts = TextEditingController(
      text: widget.nilai?['nilai_uts']?.toString() ?? '',
    );

    nilaiUas = TextEditingController(
      text: widget.nilai?['nilai_uas']?.toString() ?? '',
    );

    mahasiswaId = int.tryParse(
      widget.nilai?['mahasiswa_id']?.toString() ?? '',
    );

    mataKuliahId = int.tryParse(
      widget.nilai?['mata_kuliah_id']?.toString() ?? '',
    );

    dataMahasiswa = ambilDataMahasiswa();
    dataMataKuliah = ambilDataMataKuliah();
  }

  @override
  void dispose() {
    nilaiTugas.dispose();
    nilaiUts.dispose();
    nilaiUas.dispose();
    super.dispose();
  }

  String? validasiNilai(String? value) {
    final angka = double.tryParse(value ?? '');

    if (angka == null) {
      return 'Masukkan angka yang valid';
    }

    if (angka < 0 || angka > 100) {
      return 'Nilai harus antara 0 sampai 100';
    }

    return null;
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    if (mahasiswaId == null || mataKuliahId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih mahasiswa dan mata kuliah terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    setState(() => sedangMenyimpan = true);

    final data = {
      'mahasiswa_id': mahasiswaId,
      'mata_kuliah_id': mataKuliahId,
      'nilai_tugas': double.parse(nilaiTugas.text.trim()),
      'nilai_uts': double.parse(nilaiUts.text.trim()),
      'nilai_uas': double.parse(nilaiUas.text.trim()),
    };

    try {
      http.Response response;

      if (sedangEdit) {
        final id = int.parse(widget.nilai['id'].toString());
        response = await ubahDataNilai(id, data);
      } else {
        response = await tambahDataNilai(data);
      }

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesanError(response))),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMenyimpan = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(sedangEdit ? 'Edit Nilai' : 'Tambah Nilai'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([
          dataMahasiswa,
          dataMataKuliah,
        ]).then((hasil) => [hasil[0], hasil[1]]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal mengambil data pilihan:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final mahasiswa = snapshot.data![0];
          final mataKuliah = snapshot.data![1];

          if (mahasiswa.isEmpty || mataKuliah.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Data mahasiswa atau mata kuliah masih kosong.\n'
                  'Tambahkan minimal satu mahasiswa dan satu mata kuliah '
                  'sebelum mengisi nilai.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: mahasiswaId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Mahasiswa',
                      border: OutlineInputBorder(),
                    ),
                    items: mahasiswa.map<DropdownMenuItem<int>>((m) {
                      return DropdownMenuItem<int>(
                        value: int.parse(m['id'].toString()),
                        child: Text(
                          '${m['nama'] ?? '-'} (${m['npm'] ?? '-'})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => mahasiswaId = value);
                    },
                    validator: (value) {
                      return value == null ? 'Pilih mahasiswa' : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: mataKuliahId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Mata Kuliah',
                      border: OutlineInputBorder(),
                    ),
                    items: mataKuliah.map<DropdownMenuItem<int>>((m) {
                      return DropdownMenuItem<int>(
                        value: int.parse(m['id'].toString()),
                        child: Text(
                          '${m['kode_mk'] ?? '-'} - ${m['nama_mk'] ?? '-'}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => mataKuliahId = value);
                    },
                    validator: (value) {
                      return value == null ? 'Pilih mata kuliah' : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  kolomForm(
                    'Nilai Tugas (0-100)',
                    nilaiTugas,
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: validasiNilai,
                  ),
                  kolomForm(
                    'Nilai UTS (0-100)',
                    nilaiUts,
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: validasiNilai,
                  ),
                  kolomForm(
                    'Nilai UAS (0-100)',
                    nilaiUas,
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: validasiNilai,
                  ),
                  const SizedBox(height: 8),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Perhitungan nilai akhir:\n'
                        'Tugas 30% + UTS 30% + UAS 40%.\n'
                        'Nilai akhir dan nilai huruf dihitung otomatis '
                        'oleh Laravel.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: sedangMenyimpan ? null : simpan,
                    icon: const Icon(Icons.save),
                    label: Text(
                      sedangMenyimpan ? 'Menyimpan...' : 'Simpan Nilai',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ======================================================
// HALAMAN JADWAL KULIAH
// ======================================================

class JadwalKuliahApi extends StatefulWidget {
  const JadwalKuliahApi({super.key});

  @override
  State<JadwalKuliahApi> createState() => _JadwalKuliahApiState();
}

class _JadwalKuliahApiState extends State<JadwalKuliahApi> {
  late Future<List<dynamic>> dataJadwal;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  void muatData() {
    dataJadwal = ambilDataJadwalKuliah();
  }

  void tampilPesan(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Future<void> bukaForm([dynamic jadwal]) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormJadwalKuliah(jadwal: jadwal),
      ),
    );

    if (hasil == true && mounted) {
      setState(muatData);
    }
  }

  Future<void> hapusJadwal(dynamic jadwal) async {
    final id = int.tryParse(jadwal['id'].toString());

    if (id == null) {
      tampilPesan('ID jadwal tidak valid.');
      return;
    }

    final yakin = await konfirmasiHapus(
      context,
      'Hapus Jadwal Kuliah',
    );

    if (yakin != true || !mounted) return;

    try {
      final response = await hapusDataJadwalKuliah(id);

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        setState(muatData);
        tampilPesan('Jadwal kuliah berhasil dihapus.');
      } else {
        tampilPesan(pesanError(response));
      }
    } catch (e) {
      tampilPesan('Terjadi kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => setState(muatData),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: dataJadwal,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal mengambil jadwal:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada jadwal kuliah.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final j = daftar[index];
              final mataKuliah =
                  j['mata_kuliah'] ?? j['mataKuliah'];

              final namaMk = mataKuliah is Map
                  ? mataKuliah['nama_mk'] ?? '-'
                  : '-';

              final kodeMk = mataKuliah is Map
                  ? mataKuliah['kode_mk'] ?? '-'
                  : '-';

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.calendar_month),
                  ),
                  title: Text(
                    namaMk.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Kode: $kodeMk\n'
                    'Hari: ${j['hari'] ?? '-'}\n'
                    'Jam: ${j['jam_mulai'] ?? '-'} - '
                    '${j['jam_selesai'] ?? '-'}\n'
                    'Ruangan: ${j['ruangan'] ?? '-'}\n'
                    'Dosen: ${j['dosen'] ?? '-'}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (pilihan) {
                      if (pilihan == 'edit') bukaForm(j);
                      if (pilihan == 'hapus') hapusJadwal(j);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'hapus',
                        child: Text('Hapus'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Jadwal'),
      ),
    );
  }
}

// ======================================================
// FORM TAMBAH DAN EDIT JADWAL KULIAH
// ======================================================

class FormJadwalKuliah extends StatefulWidget {
  final dynamic jadwal;

  const FormJadwalKuliah({super.key, this.jadwal});

  @override
  State<FormJadwalKuliah> createState() =>
      _FormJadwalKuliahState();
}

class _FormJadwalKuliahState extends State<FormJadwalKuliah> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController jamMulai;
  late final TextEditingController jamSelesai;
  late final TextEditingController ruangan;
  late final TextEditingController dosen;

  late Future<List<dynamic>> dataMataKuliah;

  int? mataKuliahId;
  String hari = 'Senin';

  bool sedangMenyimpan = false;

  bool get sedangEdit => widget.jadwal != null;

  final List<String> daftarHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  @override
  void initState() {
    super.initState();

    final j = widget.jadwal;

    jamMulai = TextEditingController(
      text: j?['jam_mulai']?.toString().substring(0, 5) ?? '',
    );

    jamSelesai = TextEditingController(
      text: j?['jam_selesai']?.toString().substring(0, 5) ?? '',
    );

    ruangan = TextEditingController(
      text: j?['ruangan']?.toString() ?? '',
    );

    dosen = TextEditingController(
      text: j?['dosen']?.toString() ?? '',
    );

    mataKuliahId = int.tryParse(
      j?['mata_kuliah_id']?.toString() ?? '',
    );

    hari = j?['hari']?.toString() ?? 'Senin';

    dataMataKuliah = ambilDataMataKuliah();
  }

  @override
  void dispose() {
    jamMulai.dispose();
    jamSelesai.dispose();
    ruangan.dispose();
    dosen.dispose();
    super.dispose();
  }

  String? validasiJam(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jam wajib diisi';
    }

    final pola = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

    if (!pola.hasMatch(value.trim())) {
      return 'Gunakan format HH:mm, contoh 08:00';
    }

    return null;
  }

  Future<void> pilihJam(
    TextEditingController controller,
  ) async {
    final bagian = controller.text.split(':');

    int jam = 8;
    int menit = 0;

    if (bagian.length == 2) {
      jam = int.tryParse(bagian[0]) ?? 8;
      menit = int.tryParse(bagian[1]) ?? 0;
    }

    final hasil = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: jam, minute: menit),
    );

    if (hasil != null) {
      controller.text =
          '${hasil.hour.toString().padLeft(2, '0')}:'
          '${hasil.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    if (mataKuliahId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih mata kuliah.'),
        ),
      );
      return;
    }

    setState(() => sedangMenyimpan = true);

    final data = {
      'mata_kuliah_id': mataKuliahId,
      'hari': hari,
      'jam_mulai': jamMulai.text.trim(),
      'jam_selesai': jamSelesai.text.trim(),
      'ruangan': ruangan.text.trim(),
      'dosen': dosen.text.trim(),
    };

    try {
      http.Response response;

      if (sedangEdit) {
        final id = int.parse(widget.jadwal['id'].toString());
        response = await ubahDataJadwalKuliah(id, data);
      } else {
        response = await tambahDataJadwalKuliah(data);
      }

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesanError(response))),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMenyimpan = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          sedangEdit ? 'Edit Jadwal Kuliah' : 'Tambah Jadwal Kuliah',
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: dataMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Gagal mengambil data mata kuliah:\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final mataKuliah = snapshot.data ?? [];

          if (mataKuliah.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Belum ada data mata kuliah.\n'
                  'Tambahkan mata kuliah terlebih dahulu.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: mataKuliahId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Mata Kuliah',
                      border: OutlineInputBorder(),
                    ),
                    items: mataKuliah.map<DropdownMenuItem<int>>((m) {
                      return DropdownMenuItem<int>(
                        value: int.parse(m['id'].toString()),
                        child: Text(
                          '${m['kode_mk'] ?? '-'} - '
                          '${m['nama_mk'] ?? '-'}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => mataKuliahId = value);
                    },
                    validator: (value) {
                      return value == null
                          ? 'Pilih mata kuliah'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: hari,
                    decoration: const InputDecoration(
                      labelText: 'Hari',
                      border: OutlineInputBorder(),
                    ),
                    items: daftarHari.map((h) {
                      return DropdownMenuItem(
                        value: h,
                        child: Text(h),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => hari = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: jamMulai,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Jam Mulai',
                      hintText: 'Contoh: 08:00',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.access_time),
                    ),
                    onTap: () => pilihJam(jamMulai),
                    validator: validasiJam,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: jamSelesai,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Jam Selesai',
                      hintText: 'Contoh: 10:00',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.access_time),
                    ),
                    onTap: () => pilihJam(jamSelesai),
                    validator: validasiJam,
                  ),
                  const SizedBox(height: 12),
                  kolomForm(
                    'Ruangan',
                    ruangan,
                    validator: wajibDiisi,
                  ),
                  kolomForm(
                    'Nama Dosen',
                    dosen,
                    validator: wajibDiisi,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: sedangMenyimpan ? null : simpan,
                    icon: const Icon(Icons.save),
                    label: Text(
                      sedangMenyimpan
                          ? 'Menyimpan...'
                          : 'Simpan Jadwal',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
