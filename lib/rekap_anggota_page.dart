import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RekapAnggotaPage extends StatefulWidget {
  const RekapAnggotaPage({super.key});

  @override
  State<RekapAnggotaPage> createState() => _RekapAnggotaPageState();
}

class _RekapAnggotaPageState extends State<RekapAnggotaPage> {
  String search = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        title: const Text('Rekap Kehadiran Anggota'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('anggota')
            .orderBy('nama')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allDocs = snapshot.data!.docs;

          // FILTER SEARCH
          final filteredDocs = allDocs.where((doc) {
            final nama = (doc['nama'] ?? '').toString().toLowerCase();
            return nama.contains(search);
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL + TOTAL (TANPA RESET BUTTON)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Data Anggota Pengurus IKMM 2025/2026",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          "${allDocs.length} anggota",
                          style: TextStyle(color: Colors.grey.shade700),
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

              // SEARCH
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      search = value.toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Cari nama anggota...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // LIST
              Expanded(
                child: filteredDocs.isEmpty
                    ? const Center(child: Text("Nama tidak ditemukan"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          final data =
                              filteredDocs[index].data()
                                  as Map<String, dynamic>;

                          final riwayat = Map<String, dynamic>.from(
                            data['riwayatAbsensi'] ?? {},
                          );

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 3,
                            child: ExpansionTile(
                              title: Text(
                                data['nama'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    '${data['jurusan']} • ${data['angkatan']}',
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _badge(
                                        'Hadir',
                                        data['hadir'] ?? 0,
                                        Colors.green,
                                      ),
                                      _badge(
                                        'Izin',
                                        data['izin'] ?? 0,
                                        Colors.orange,
                                      ),
                                      _badge(
                                        'Alpa',
                                        data['alpa'] ?? 0,
                                        Colors.red,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              children: riwayat.entries.map((entry) {
                                return ListTile(
                                  title: Text(entry.key),
                                  trailing: Text(entry.value),
                                );
                              }).toList(),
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

  Widget _badge(String label, int total, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: $total',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
