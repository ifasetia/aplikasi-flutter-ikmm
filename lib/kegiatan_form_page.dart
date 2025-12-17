import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class KegiatanFormPage extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existingData;

  const KegiatanFormPage({super.key, this.docId, this.existingData});

  @override
  State<KegiatanFormPage> createState() => _KegiatanFormPageState();
}

class _KegiatanFormPageState extends State<KegiatanFormPage> {
  final TextEditingController namaC = TextEditingController();
  final TextEditingController tanggalC = TextEditingController();
  final TextEditingController lokasiC = TextEditingController();

  DateTime? selectedDate;
  String? selectedJenis;

  final CollectionReference kegiatanRef = FirebaseFirestore.instance.collection(
    'kegiatan',
  );

  final List<String> jenisList = ["Rapat Evaluasi", "Rapat Proker"];

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      selectedJenis = widget.existingData!['jenis'];
      namaC.text = widget.existingData!['nama'];
      lokasiC.text = widget.existingData!['lokasi'];

      final tgl = (widget.existingData!['tanggal'] as Timestamp).toDate();
      selectedDate = tgl;
      tanggalC.text = DateFormat('dd MMMM yyyy').format(tgl);
    }
  }

  Future<void> pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        tanggalC.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  Future<void> simpanKegiatan() async {
    if (selectedJenis == null ||
        namaC.text.trim().isEmpty ||
        selectedDate == null ||
        lokasiC.text.trim().isEmpty) {
      _showSnack("Semua field wajib diisi");
      return;
    }

    final keyKegiatan =
        "${selectedJenis}_${namaC.text.toLowerCase().trim()}_${DateFormat('yyyyMMdd').format(selectedDate!)}";

    final data = {
      "jenis": selectedJenis,
      "nama": namaC.text.trim(),
      "tanggal": Timestamp.fromDate(selectedDate!),
      "lokasi": lokasiC.text.trim(),
      "keyKegiatan": keyKegiatan,
      "updatedAt": Timestamp.now(),
    };

    if (widget.docId != null) {
      // Update berdasarkan docId
      await kegiatanRef.doc(widget.docId).update(data);
    } else {
      // Cek berdasarkan keyKegiatan (untuk mencegah duplikat)
      final cek = await kegiatanRef
          .where('keyKegiatan', isEqualTo: keyKegiatan)
          .limit(1)
          .get();

      if (cek.docs.isNotEmpty) {
        await kegiatanRef.doc(cek.docs.first.id).update(data);
      } else {
        await kegiatanRef.add({...data, "createdAt": Timestamp.now()});
      }
    }

    if (!mounted) return;

    _showSnack("Kegiatan berhasil disimpan");
    Navigator.pop(context, true);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        title: Text(widget.docId == null ? "Tambah Kegiatan" : "Edit Kegiatan"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Jenis Kegiatan"),
            _box(
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  hint: const Text("Pilih Jenis"),
                  value: selectedJenis,
                  isExpanded: true,
                  items: jenisList
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedJenis = v),
                ),
              ),
            ),
            const SizedBox(height: 12),

            const Text("Nama Kegiatan"),
            _box(
              TextField(
                controller: namaC,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Contoh: Rapat Bulanan",
                ),
              ),
            ),
            const SizedBox(height: 12),

            const Text("Tanggal"),
            InkWell(
              onTap: pilihTanggal,
              child: _box(
                Text(
                  tanggalC.text.isEmpty ? "Pilih Tanggal" : tanggalC.text,
                  style: TextStyle(
                    color: tanggalC.text.isEmpty
                        ? Colors.grey.shade600
                        : Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            const Text("Lokasi"),
            _box(
              TextField(
                controller: lokasiC,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Contoh: Ampera Hafiz",
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: simpanKegiatan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text("SIMPAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(Widget child) => Container(
    height: 55,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    margin: const EdgeInsets.only(top: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    alignment: Alignment.centerLeft,
    child: child,
  );
}
