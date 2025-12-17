import 'package:cloud_firestore/cloud_firestore.dart';

class Kegiatan {
  final String id;
  final String jenis;
  final String nama;
  final DateTime tanggal;
  final String lokasi;

  /// KEY UNIK → ANTI DUPLIKAT
  final String keyKegiatan;

  Kegiatan({
    required this.id,
    required this.jenis,
    required this.nama,
    required this.tanggal,
    required this.lokasi,
    required this.keyKegiatan,
  });

  factory Kegiatan.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Kegiatan(
      id: doc.id,
      jenis: data['jenis'],
      nama: data['nama'],
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      lokasi: data['lokasi'],
      keyKegiatan: data['keyKegiatan'], // 🔥 AMBIL DARI FIRESTORE
    );
  }
}
