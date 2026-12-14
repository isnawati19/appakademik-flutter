import 'package:flutter/material.dart';

import '../controllers/matakuliah_controller.dart';
import '../models/mata_kuliah.dart';

class MatakuliahView extends StatefulWidget {
  const MatakuliahView({super.key});

  @override
  State<MatakuliahView> createState() => _MataKuliahListState();
}

class _MataKuliahListState extends State<MatakuliahView> {
  late Future<List<MataKuliah>> futureMataKuliah;

  @override
  void initState() {
    super.initState();
    futureMataKuliah = ApiService().fetchMataKuliah();
  }

  Future<void> _showForm(
    BuildContext context, {
    MataKuliah? mataKuliah,
  }) async {
    final kodeController =
        TextEditingController(text: mataKuliah?.kode ?? '');
    final namaController =
        TextEditingController(text: mataKuliah?.matakuliah ?? '');
    final sksController = TextEditingController(
      text: mataKuliah?.sks.toString() ?? '',
    );
    final semesterController = TextEditingController(
      text: mataKuliah?.semester.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            mataKuliah == null
                ? 'Tambah Mata Kuliah'
                : 'Ubah Mata Kuliah',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  decoration: const InputDecoration(
                    labelText: 'Kode Mata Kuliah',
                  ),
                ),
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                  ),
                ),
                TextField(
                  controller: sksController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'SKS'),
                ),
                TextField(
                  controller: semesterController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Semester'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final sks = int.tryParse(sksController.text);
                final semester = int.tryParse(semesterController.text);

                if (kodeController.text.isEmpty ||
                    namaController.text.isEmpty ||
                    sks == null ||
                    semester == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lengkapi semua data dengan benar'),
                    ),
                  );
                  return;
                }

                final data = MataKuliah(
                  id: mataKuliah?.id ?? 0,
                  kode: kodeController.text,
                  matakuliah: namaController.text,
                  sks: sks,
                  semester: semester,
                );

                try {
                  if (mataKuliah == null) {
                    await ApiService().createMataKuliah(data);
                  } else {
                    await ApiService()
                        .updateMataKuliah(mataKuliah.id, data);
                  }

                  if (!context.mounted) return;
                  Navigator.of(context).pop();

                  setState(() {
                    futureMataKuliah =
                        ApiService().fetchMataKuliah();
                  });
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal: $e')),
                  );
                }
              },
              child: Text(mataKuliah == null ? 'Tambah' : 'Ubah'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );

    kodeController.dispose();
    namaController.dispose();
    sksController.dispose();
    semesterController.dispose();
  }

  Future<void> _deleteMataKuliah(int id) async {
    try {
      await ApiService().deleteMataKuliah(id);

      setState(() {
        futureMataKuliah = ApiService().fetchMataKuliah();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mata Kuliah'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
        ],
      ),
      body: FutureBuilder<List<MataKuliah>>(
        future: futureMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Data Mata Kuliah Kosong'),
            );
          }

          final mataKuliahs = snapshot.data!;

          return ListView.builder(
            itemCount: mataKuliahs.length,
            itemBuilder: (context, index) {
              final data = mataKuliahs[index];

              return ListTile(
                title: Text(data.matakuliah),
                subtitle: Text(
                  'Kode: ${data.kode}, SKS: ${data.sks}, '
                  'Semester: ${data.semester}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showForm(
                        context,
                        mataKuliah: data,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteMataKuliah(data.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
