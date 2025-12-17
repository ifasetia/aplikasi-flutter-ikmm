import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class KelolaAnggotaListPage extends StatelessWidget {
  const KelolaAnggotaListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final anggotaCollection = FirebaseFirestore.instance.collection('anggota');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        elevation: 2,
        title: const Text(
          'Kelola Anggota',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: anggotaCollection.orderBy('nama').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final anggotaList = snapshot.data!.docs;
          final totalAnggota = anggotaList.length;

          return Column(
            children: [
              // ======= JUDUL & TOTAL =======
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daftar Anggota Pengurus IKMM 2025/2026',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '$totalAnggota anggota',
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

              // ======= LIST ANGGOTA =======
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: anggotaList.length,
                  itemBuilder: (context, index) {
                    final item = anggotaList[index];
                    final data = item.data() as Map<String, dynamic>;
                    final nama = data['nama'] ?? '';
                    final jurusan = data['jurusan'] ?? '';
                    final angkatan = data['angkatan'] ?? '';

                    // Gradient Avatar Colors
                    final colors = [Colors.red.shade400, Colors.red.shade200];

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
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.transparent,
                            child: Container(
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
                                nama.isNotEmpty ? nama[0] : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            '$jurusan • $angkatan',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          trailing: PopupMenuButton<String>(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                Navigator.pushNamed(
                                  context,
                                  '/anggota/form',
                                  arguments: {
                                    'docId': item.id,
                                    'existingData': data,
                                  },
                                );
                              } else if (value == 'hapus') {
                                anggotaCollection.doc(item.id).delete();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Anggota berhasil dihapus'),
                                  ),
                                );
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit Anggota'),
                              ),
                              PopupMenuItem(
                                value: 'hapus',
                                child: Text('Hapus Anggota'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/anggota/form'),
        backgroundColor: const Color(0xFFB51D1D),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
