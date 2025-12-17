import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class KegiatanPage extends StatefulWidget {
  const KegiatanPage({super.key});

  @override
  State<KegiatanPage> createState() => _KegiatanPageState();
}

class _KegiatanPageState extends State<KegiatanPage> {
  final TextEditingController namaC = TextEditingController();
  final TextEditingController lokasiC = TextEditingController();
  final TextEditingController tanggalC = TextEditingController();

  final CollectionReference kegiatanCollection = FirebaseFirestore.instance
      .collection('kegiatan');

  Future<void> pilihTanggal() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        tanggalC.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  void tambahKegiatan() {
    if (namaC.text.isEmpty || tanggalC.text.isEmpty || lokasiC.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi')));
      return;
    }

    // Simpan ke Firestore
    kegiatanCollection.add({
      'nama': namaC.text,
      'tanggal': tanggalC.text,
      'lokasi': lokasiC.text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    namaC.clear();
    tanggalC.clear();
    lokasiC.clear();
  }

  void hapusKegiatan(String docId) {
    kegiatanCollection.doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Kegiatan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // FORM INPUT
            TextField(
              controller: namaC,
              decoration: const InputDecoration(labelText: 'Nama Kegiatan'),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: tanggalC,
              readOnly: true,
              onTap: pilihTanggal,
              decoration: const InputDecoration(
                labelText: 'Tanggal Kegiatan',
                suffixIcon: Icon(Icons.date_range),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: lokasiC,
              decoration: const InputDecoration(labelText: 'Lokasi'),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: tambahKegiatan,
                child: const Text('Tambah Kegiatan'),
              ),
            ),
            const SizedBox(height: 20),

            // LIST KEGIATAN REAL-TIME
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: kegiatanCollection
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final kegiatanList = snapshot.data!.docs;

                  if (kegiatanList.isEmpty) {
                    return const Center(child: Text('Belum ada kegiatan'));
                  }

                  return ListView.builder(
                    itemCount: kegiatanList.length,
                    itemBuilder: (context, index) {
                      final item = kegiatanList[index];
                      final data = item.data() as Map<String, dynamic>;

                      return Card(
                        child: ListTile(
                          title: Text(data['nama'] ?? ''),
                          subtitle: Text(
                            "${data['tanggal']} • ${data['lokasi']}",
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => hapusKegiatan(item.id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
