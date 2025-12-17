import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';

// ===== IMPORT PAGE =====
import 'splash_screen.dart';
import 'login_page.dart';
import 'dashboard_page.dart';
import 'absensi_page.dart';
import 'absensi_detail_page.dart';
import 'anggota_list_page.dart';
import 'anggota_form_page.dart';
import 'kegiatan_page.dart';
import 'kegiatan_form_page.dart';
import 'kelola_anggota_list.dart';
import 'kelola_kegiatan_page.dart';
import 'rekap_page.dart';
import 'rekap_anggota_page.dart';
import 'rekap_detail_page.dart';

// ===== MODEL =====
import 'data/kegiatan_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 🚀 WAJIB: start dari splash
      home: const SplashScreen(),

      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/auth':
            return MaterialPageRoute(builder: (_) => const AuthWrapper());

          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginPage());

          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const DashboardPage());

          // ================= ABSENSI =================
          case '/absensi':
            return MaterialPageRoute(builder: (_) => const AbsensiPage());

          case '/absensi/detail':
            final kegiatan = settings.arguments as Kegiatan;
            return MaterialPageRoute(
              builder: (_) => AbsensiDetailPage(kegiatan: kegiatan),
            );

          // ================= ANGGOTA =================
          case '/anggota/list':
            return MaterialPageRoute(builder: (_) => const AnggotaListPage());

          case '/anggota/form':
            return MaterialPageRoute(builder: (_) => const AnggotaFormPage());

          case '/kelola/anggota':
            return MaterialPageRoute(
              builder: (_) => const KelolaAnggotaListPage(),
            );

          // ================= KEGIATAN =================
          case '/kegiatan':
            return MaterialPageRoute(builder: (_) => const KegiatanPage());

          case '/kegiatan/form':
            return MaterialPageRoute(builder: (_) => const KegiatanFormPage());

          case '/kelola/kegiatan':
            return MaterialPageRoute(
              builder: (_) => const KelolaKegiatanPage(),
            );

          // ================= REKAP =================
          case '/rekap':
            return MaterialPageRoute(builder: (_) => const RekapPage());

          case '/rekap/anggota':
            return MaterialPageRoute(builder: (_) => const RekapAnggotaPage());

          case '/rekap/detail':
            final data = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => RekapDetailPage(absensiData: data),
            );

          default:
            return null;
        }
      },
    );
  }
}

// ================= AUTH WRAPPER =================
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const DashboardPage();
        }

        return const LoginPage();
      },
    );
  }
}
