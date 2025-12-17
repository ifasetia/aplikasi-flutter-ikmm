import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'absensi_page.dart';
import 'rekap_page.dart';
import 'kelola_anggota_list.dart';
import 'kelola_kegiatan_page.dart';
import 'rekap_anggota_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        elevation: 0,
        title: Row(
          children: [
            Image.asset('assets/images/logo_ikmm.png', height: 36),
            const SizedBox(width: 10),
            const Text(
              'Sistem Absensi IKMM',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),

      // ================= BODY =================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Dashboard",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Ringkasan sistem absensi IKMM",
              style: TextStyle(color: Colors.grey.shade600),
            ),

            const SizedBox(height: 26),

            // ================= STAT ANGGOTA =================
            Center(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.65,
                child: _statFirestore(
                  icon: Icons.people_alt_rounded,
                  label: "Anggota",
                  collection: "anggota",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RekapAnggotaPage(),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              "Menu Utama",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),

            // ================= MENU GRID =================
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _menuCard(
                  icon: Icons.edit_calendar,
                  label: "Absensi",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AbsensiPage()),
                  ),
                ),
                _menuCard(
                  icon: Icons.assignment_turned_in,
                  label: "Rekap Kehadiran",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RekapPage()),
                  ),
                ),
                _menuCard(
                  icon: Icons.group,
                  label: "Kelola Anggota",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KelolaAnggotaListPage(),
                    ),
                  ),
                ),
                _menuCard(
                  icon: Icons.event_note,
                  label: "Kelola Kegiatan",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KelolaKegiatanPage(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= LOGOUT =================
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Yakin mau logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  // ================= STAT FIRESTORE =================
  Widget _statFirestore({
    required IconData icon,
    required String label,
    required String collection,
    VoidCallback? onTap,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(collection).snapshots(),
      builder: (context, snapshot) {
        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
        return _statCard(
          icon: icon,
          value: count.toString(),
          label: label,
          onTap: onTap,
        );
      },
    );
  }

  // ================= STAT CARD (LEBIH KECIL & CENTER) =================
  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.red.shade500, Colors.red.shade300],
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 34),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ================= MENU CARD =================
  Widget _menuCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 38, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
