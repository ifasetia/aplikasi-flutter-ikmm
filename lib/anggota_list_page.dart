import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnggotaListPage extends StatefulWidget {
  const AnggotaListPage({super.key});

  @override
  State<AnggotaListPage> createState() => _AnggotaListPageState();
}

class _AnggotaListPageState extends State<AnggotaListPage> {
  final CollectionReference anggotaCollection = FirebaseFirestore.instance
      .collection('anggota');

  // ======================
  // HAPUS ANGGOTA
  // ======================
  Future<void> hapusAnggota(String docId) async {
    try {
      await anggotaCollection.doc(docId).delete();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Anggota berhasil dihapus')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus anggota: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Anggota')),

      // ======================
      // TOMBOL TAMBAH
      // ======================
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/anggota/form');
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: anggotaCollection
            .orderBy('created_at', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada anggota'));
          }

          final anggotaDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: anggotaDocs.length,
            itemBuilder: (context, index) {
              final doc = anggotaDocs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      data['nama'][0],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(data['nama'] ?? ''),
                  subtitle: Text(
                    '${data['jurusan'] ?? ''} • Angkatan ${data['angkatan'] ?? ''}',
                  ),

                  // ======================
                  // AKSI CRUD
                  // ======================
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.pushNamed(
                          context,
                          '/anggota/form',
                          arguments: doc.id,
                        );
                      } else if (value == 'hapus') {
                        hapusAnggota(doc.id);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
