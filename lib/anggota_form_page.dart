import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnggotaFormPage extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existingData;

  const AnggotaFormPage({super.key, this.docId, this.existingData});

  @override
  State<AnggotaFormPage> createState() => _AnggotaFormPageState();
}

class _AnggotaFormPageState extends State<AnggotaFormPage> {
  final TextEditingController namaC = TextEditingController();
  final TextEditingController jurusanC = TextEditingController();
  final TextEditingController angkatanC = TextEditingController();

  final CollectionReference anggotaRef = FirebaseFirestore.instance.collection(
    'anggota',
  );

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      namaC.text = widget.existingData!['nama'];
      jurusanC.text = widget.existingData!['jurusan'];
      angkatanC.text = widget.existingData!['angkatan'];
    }
  }

  Future<void> simpanData() async {
    if (namaC.text.isEmpty || jurusanC.text.isEmpty || angkatanC.text.isEmpty) {
      _alert("Semua field wajib diisi");
      return;
    }

    final namaInput = namaC.text.trim().toLowerCase();

    // ===== CEK DUPLIKAT SAAT TAMBAH =====
    if (widget.docId == null) {
      final cek = await anggotaRef
          .where('nama_lower', isEqualTo: namaInput)
          .get();

      if (cek.docs.isNotEmpty) {
        _alert("Anggota dengan nama ini sudah terdaftar");
        return;
      }
    }

    if (widget.docId != null) {
      // UPDATE
      await anggotaRef.doc(widget.docId).update({
        'jurusan': jurusanC.text,
        'angkatan': angkatanC.text,
      });

      _alert("Data anggota berhasil diperbarui", back: true);
    } else {
      // TAMBAH BARU
      await anggotaRef.add({
        'nama': namaC.text.trim(),
        'nama_lower': namaInput,
        'jurusan': jurusanC.text,
        'angkatan': angkatanC.text,
        'createdAt': Timestamp.now(),
      });

      _alert("Anggota berhasil ditambahkan", back: true);
    }
  }

  void _alert(String msg, {bool back = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

    if (back) {
      Future.delayed(const Duration(milliseconds: 600), () {
        Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.docId != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        title: Text(isEdit ? 'Edit Anggota' : 'Tambah Anggota'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaC,
              enabled: !isEdit,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: jurusanC,
              decoration: const InputDecoration(
                labelText: 'Jurusan',
                prefixIcon: Icon(Icons.school),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: angkatanC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Angkatan',
                prefixIcon: Icon(Icons.date_range),
              ),
            ),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB51D1D),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(isEdit ? 'UPDATE' : 'SIMPAN'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
