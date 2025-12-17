import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'data/kegiatan_data.dart';

class AbsensiDetailPage extends StatefulWidget {
  final Kegiatan kegiatan;

  const AbsensiDetailPage({super.key, required this.kegiatan});

  @override
  State<AbsensiDetailPage> createState() => _AbsensiDetailPageState();
}

class _AbsensiDetailPageState extends State<AbsensiDetailPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// key = NAMA ANGGOTA, value = Hadir / Izin / Alpa
  final Map<String, String> kehadiran = {};

  String? absensiDocId;

  @override
  void initState() {
    super.initState();
    _loadAbsensiJikaAda();
  }

  Future<void> _loadAbsensiJikaAda() async {
    final cek = await _firestore
        .collection('absensi')
        .where('keyKegiatan', isEqualTo: widget.kegiatan.keyKegiatan)
        .limit(1)
        .get();

    if (cek.docs.isNotEmpty) {
      final doc = cek.docs.first;
      absensiDocId = doc.id;

      final Map<String, dynamic> data = Map<String, dynamic>.from(
        doc['kehadiran'] ?? {},
      );

      setState(() {
        data.forEach((k, v) {
          kehadiran[k] = v.toString();
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        title: const Text("Detail Absensi"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Jenis: ${widget.kegiatan.jenis}"),
            Text("Nama: ${widget.kegiatan.nama}"),
            Text(
              "Tanggal: ${widget.kegiatan.tanggal.day}-"
              "${widget.kegiatan.tanggal.month}-"
              "${widget.kegiatan.tanggal.year}",
            ),
            Text("Lokasi: ${widget.kegiatan.lokasi}"),
            const Divider(height: 30),
            const Text(
              "Daftar Kehadiran",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('anggota')
                    .orderBy('nama')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final anggotaList = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: anggotaList.length,
                    itemBuilder: (context, index) {
                      final doc = anggotaList[index];
                      final String nama = doc['nama'];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(nama),
                          trailing: DropdownButton<String>(
                            value: kehadiran[nama],
                            hint: const Text("Pilih"),
                            items: const [
                              DropdownMenuItem(
                                value: "Hadir",
                                child: Text("Hadir"),
                              ),
                              DropdownMenuItem(
                                value: "Izin",
                                child: Text("Izin"),
                              ),
                              DropdownMenuItem(
                                value: "Alpa",
                                child: Text("Alpa"),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() {
                                kehadiran[nama] = v!;
                              });
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                ),
                onPressed: simpanAbsensi,
                child: const Text("SIMPAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= SIMPAN ABSENSI CEPAT TANPA DELAY =================
  Future<void> simpanAbsensi() async {
    final refAbsensi = _firestore.collection('absensi');
    final refAnggota = _firestore.collection('anggota');

    int totalHadir = 0;
    int totalTidakHadir = 0;

    kehadiran.forEach((_, v) {
      if (v == "Hadir") {
        totalHadir++;
      } else {
        totalTidakHadir++;
      }
    });

    final dataAbsensi = {
      'keyKegiatan': widget.kegiatan.keyKegiatan,
      'kegiatanId': widget.kegiatan.id,
      'namaKegiatan': widget.kegiatan.nama,
      'jenis': widget.kegiatan.jenis,
      'tanggal': Timestamp.fromDate(widget.kegiatan.tanggal),
      'lokasi': widget.kegiatan.lokasi,
      'kehadiran': kehadiran,
      'totalHadir': totalHadir,
      'totalTidakHadir': totalTidakHadir,
      'updatedAt': Timestamp.now(),
    };

    try {
      // Simpan/update absensi
      if (absensiDocId != null) {
        await refAbsensi.doc(absensiDocId).update(dataAbsensi);
      } else {
        final doc = await refAbsensi.add({
          ...dataAbsensi,
          'createdAt': Timestamp.now(),
        });
        absensiDocId = doc.id;
      }

      // Tampilkan snackbar cepat & balik halaman
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Absensi berhasil disimpan"),
          backgroundColor: Colors.grey,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop(true);

      // Update Firestore di background
      for (final entry in kehadiran.entries) {
        final nama = entry.key;
        final statusBaru = entry.value;

        refAnggota.where('nama', isEqualTo: nama).limit(1).get().then((snap) {
          if (snap.docs.isEmpty) return;

          final docRef = refAnggota.doc(snap.docs.first.id);

          _firestore.runTransaction((tx) async {
            final doc = await tx.get(docRef);
            final data = doc.data() as Map<String, dynamic>;

            final Map<String, dynamic> rekap = Map<String, dynamic>.from(
              data['rekapKegiatan'] ?? {},
            );
            final Map<String, dynamic> riwayat = Map<String, dynamic>.from(
              data['riwayatAbsensi'] ?? {},
            );

            final statusLama = rekap[widget.kegiatan.keyKegiatan];

            if (statusLama != null && statusLama != statusBaru) {
              if (statusLama == "Hadir")
                tx.update(docRef, {'hadir': FieldValue.increment(-1)});
              if (statusLama == "Izin")
                tx.update(docRef, {'izin': FieldValue.increment(-1)});
              if (statusLama == "Alpa")
                tx.update(docRef, {'alpa': FieldValue.increment(-1)});
            }

            if (statusLama != statusBaru) {
              if (statusBaru == "Hadir")
                tx.update(docRef, {'hadir': FieldValue.increment(1)});
              if (statusBaru == "Izin")
                tx.update(docRef, {'izin': FieldValue.increment(1)});
              if (statusBaru == "Alpa")
                tx.update(docRef, {'alpa': FieldValue.increment(1)});
            }

            rekap[widget.kegiatan.keyKegiatan] = statusBaru;
            riwayat[widget.kegiatan.keyKegiatan] = statusBaru;
            tx.update(docRef, {
              'rekapKegiatan': rekap,
              'riwayatAbsensi': riwayat,
            });
          });
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menyimpan absensi: $e")));
    }
  }
}
