import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AbsensiData extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// list anggota dari firebase
  List<Map<String, dynamic>> anggotaList = [];

  /// status absensi sementara (local state)
  final Map<String, String> status = {};

  /// ambil data anggota dari firestore
  Future<void> fetchAnggota() async {
    final snapshot = await _firestore.collection('anggota').get();

    anggotaList = snapshot.docs.map((doc) {
      return {'id': doc.id, 'nama': doc['nama']};
    }).toList();

    notifyListeners();
  }

  /// update status absensi
  void updateStatus(String anggotaId, String nilai) {
    status[anggotaId] = nilai;
    notifyListeners();
  }

  /// simpan absensi ke firestore
  Future<void> simpanAbsensi() async {
    final tanggal = DateTime.now().toIso8601String().substring(0, 10);

    for (var anggota in anggotaList) {
      final anggotaId = anggota['id'];
      final nama = anggota['nama'];
      final nilai = status[anggotaId] ?? 'Tidak Hadir';

      await _firestore.collection('absensi').add({
        'anggotaId': anggotaId,
        'nama': nama,
        'status': nilai,
        'tanggal': tanggal,
        'createdAt': Timestamp.now(),
      });
    }

    status.clear();
    notifyListeners();
  }
}

/// GLOBAL INSTANCE
AbsensiData absensiGlobal = AbsensiData();
