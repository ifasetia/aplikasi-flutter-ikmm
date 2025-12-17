import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'kegiatan_form_page.dart';

class KelolaKegiatanPage extends StatelessWidget {
  const KelolaKegiatanPage({super.key});

  /// 🔥 HAPUS KEGIATAN + ABSENSI TERKAIT
  Future<void> hapusKegiatan(BuildContext context, String kegiatanId) async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    try {
      // hapus kegiatan
      final kegiatanRef = firestore.collection('kegiatan').doc(kegiatanId);
      batch.delete(kegiatanRef);

      // hapus semua absensi yg terkait kegiatan ini
      final absensiSnap = await firestore
          .collection('absensi')
          .where('kegiatanId', isEqualTo: kegiatanId)
          .get();

      for (var doc in absensiSnap.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kegiatan & absensi berhasil dihapus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final kegiatanCollection = FirebaseFirestore.instance.collection(
      'kegiatan',
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        elevation: 2,
        title: const Text(
          'Kelola Kegiatan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFB51D1D),
        child: const Icon(Icons.add, size: 28),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const KegiatanFormPage()),
          );
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: kegiatanCollection
            .orderBy('tanggal', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          final totalKegiatan = docs.length;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada kegiatan',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daftar Kegiatan IKMM 2025/2026',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '$totalKegiatan kegiatan',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade400,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final tanggal = (data['tanggal'] as Timestamp).toDate();

                    final colors = [
                      Colors.red.shade400.withOpacity(0.8),
                      Colors.red.shade200.withOpacity(0.8),
                    ];

                    return Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: Colors.black26,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: colors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              data['nama'][0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          title: Text(
                            data['nama'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            '${DateFormat('dd MMM yyyy').format(tanggal)} • ${data['lokasi']}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          trailing: PopupMenuButton<String>(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => KegiatanFormPage(
                                      docId: doc.id,
                                      existingData: data,
                                    ),
                                  ),
                                );
                              } else if (value == 'hapus') {
                                hapusKegiatan(context, doc.id);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit Kegiatan'),
                              ),
                              PopupMenuItem(
                                value: 'hapus',
                                child: Text('Hapus Kegiatan'),
                              ),
                            ],
                            icon: const Icon(
                              Icons.more_vert,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
