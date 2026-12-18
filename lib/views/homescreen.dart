import 'package:flutter/material.dart';
import 'matakuliah_view.dart';
import 'jadwal_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.blueAccent,
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.blue,
              ),
              child: Column(
                children: [
                  Image.network(
                    'https://uniska-bjm.ac.id/wp-content/uploads/2021/08/logo-uniska-ok-300x300.png',
                    width: 100,
                    height: 90,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Menu Mata Kuliah
            ListTile(
              leading: const Icon(Icons.verified_user_sharp),
              title: const Text('Mata Kuliah'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MatakuliahView(),
                  ),
                );
              },
            ),

            // Menu Mahasiswa
            ListTile(
              leading: const Icon(Icons.emoji_people_rounded),
              title: const Text('Mahasiswa'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu Mahasiswa belum dibuat'),
                  ),
                );
              },
            ),

            // Menu Jadwal Kuliah
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Jadwal Kuliah'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const JadwalPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      body: const Center(
        child: Text(
          'PRAKTIKUM MOBILE SEMESTER 7/8',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
