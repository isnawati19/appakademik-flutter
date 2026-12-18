import 'package:flutter/material.dart';
import '../models/jadwal.dart';
import '../controllers/jadwal_controller.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final JadwalController controller = JadwalController();

  List<Jadwal> daftarJadwal = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    tampilkanJadwal();
  }

  Future<void> tampilkanJadwal() async {
    try {
      final data = await controller.getJadwal();

      if (!mounted) return;

      setState(() {
        daftarJadwal = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil jadwal: $e')),
      );
    }
  }

  Future<void> formJadwal({Jadwal? jadwal}) async {
    final namaController = TextEditingController(
      text: jadwal?.namaMatakuliah ?? '',
    );
    final tanggalController = TextEditingController(
      text: jadwal?.tanggal ?? '',
    );
    final jamController = TextEditingController(
      text: jadwal?.jam ?? '',
    );
    final ruanganController = TextEditingController(
      text: jadwal?.ruangan ?? '',
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(jadwal == null ? 'Tambah Jadwal' : 'Edit Jadwal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                  ),
                ),
                TextField(
                  controller: tanggalController,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal (YYYY-MM-DD)',
                    hintText: '2026-12-18',
                  ),
                ),
                TextField(
                  controller: jamController,
                  decoration: const InputDecoration(
                    labelText: 'Jam (HH:MM:SS)',
                    hintText: '08:00:00',
                  ),
                ),
                TextField(
                  controller: ruanganController,
                  decoration: const InputDecoration(
                    labelText: 'Ruangan',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (namaController.text.trim().isEmpty ||
                    tanggalController.text.trim().isEmpty ||
                    jamController.text.trim().isEmpty ||
                    ruanganController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Semua data wajib diisi'),
                    ),
                  );
                  return;
                }

                final data = Jadwal(
                  id: jadwal?.id,
                  namaMatakuliah: namaController.text.trim(),
                  tanggal: tanggalController.text.trim(),
                  jam: jamController.text.trim(),
                  ruangan: ruanganController.text.trim(),
                );

                try {
                  bool berhasil;

                  if (jadwal == null) {
                    berhasil = await controller.tambahJadwal(data);
                  } else {
                    berhasil = await controller.updateJadwal(data);
                  }

                  if (!context.mounted) return;

                  if (berhasil) {
                    Navigator.pop(context);
                    tampilkanJadwal();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Data jadwal berhasil disimpan'),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Gagal menyimpan data jadwal'),
                      ),
                    );
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text('Terjadi kesalahan: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    namaController.dispose();
    tanggalController.dispose();
    jamController.dispose();
    ruanganController.dispose();
  }

  Future<void> hapusJadwal(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: const Text('Apakah kamu yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      final berhasil = await controller.hapusJadwal(id);

      if (!mounted) return;

      if (berhasil) {
        tampilkanJadwal();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            berhasil ? 'Jadwal berhasil dihapus' : 'Gagal menghapus jadwal',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
        backgroundColor: Colors.blueAccent,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : daftarJadwal.isEmpty
              ? const Center(child: Text('Belum ada data jadwal'))
              : RefreshIndicator(
                  onRefresh: tampilkanJadwal,
                  child: ListView.builder(
                    itemCount: daftarJadwal.length,
                    itemBuilder: (context, index) {
                      final jadwal = daftarJadwal[index];

                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: const Icon(
                            Icons.schedule,
                            color: Colors.blue,
                          ),
                          title: Text(jadwal.namaMatakuliah),
                          subtitle: Text(
                            'Tanggal: ${jadwal.tanggal}\n'
                            'Jam: ${jadwal.jam}\n'
                            'Ruangan: ${jadwal.ruangan}',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                formJadwal(jadwal: jadwal);
                              } else if (value == 'hapus') {
                                hapusJadwal(jadwal.id!);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              const PopupMenuItem(
                                value: 'hapus',
                                child: Text('Hapus'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => formJadwal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
