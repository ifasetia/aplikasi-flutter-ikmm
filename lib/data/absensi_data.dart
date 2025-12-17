import 'package:cloud_firestore/cloud_firestore.dart';

class Absensi {
  final String id;
  final String anggotaId;
  final String status;
  final String kegiatan;
  final String tanggal;
  final Timestamp createdAt;

  Absensi({
    required this.id,
    required this.anggotaId,
    required this.status,
    required this.kegiatan,
    required this.tanggal,
    required this.createdAt,
  });

  /// dari Firestore
  factory Absensi.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Absensi(
      id: doc.id,
      anggotaId: data['anggotaId'],
      status: data['status'],
      kegiatan: data['kegiatan'],
      tanggal: data['tanggal'],
      createdAt: data['createdAt'],
    );
  }

  /// ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'anggotaId': anggotaId,
      'status': status,
      'kegiatan': kegiatan,
      'tanggal': tanggal,
      'createdAt': createdAt,
    };
  }
}
