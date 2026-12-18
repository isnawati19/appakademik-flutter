import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/jadwal.dart';

class JadwalController {
  // Alamat API untuk Flutter yang dijalankan melalui Chrome
  final String baseUrl = 'http://127.0.0.1:8000/api/jadwal';

  // Menampilkan semua jadwal
  Future<List<Jadwal>> getJadwal() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Accept': 'application/json',
        },
      );

      print('STATUS JADWAL: ${response.statusCode}');
      print('HASIL JADWAL: ${response.body}');

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((item) => Jadwal.fromJson(item)).toList();
      } else {
        throw Exception('Gagal mengambil data jadwal');
      }
    } catch (e) {
      print('ERROR GET JADWAL: $e');
      rethrow;
    }
  }

  // Menambahkan jadwal
  Future<bool> tambahJadwal(Jadwal jadwal) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(jadwal.toJson()),
      );

      print('STATUS TAMBAH: ${response.statusCode}');
      print('HASIL TAMBAH: ${response.body}');

      return response.statusCode == 201;
    } catch (e) {
      print('ERROR TAMBAH JADWAL: $e');
      return false;
    }
  }

  // Mengubah jadwal
  Future<bool> updateJadwal(Jadwal jadwal) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/${jadwal.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(jadwal.toJson()),
      );

      print('STATUS UPDATE: ${response.statusCode}');
      print('HASIL UPDATE: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('ERROR UPDATE JADWAL: $e');
      return false;
    }
  }

  // Menghapus jadwal
  Future<bool> hapusJadwal(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Accept': 'application/json',
        },
      );

      print('STATUS HAPUS: ${response.statusCode}');
      print('HASIL HAPUS: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('ERROR HAPUS JADWAL: $e');
      return false;
    }
  }
}
