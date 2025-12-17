import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

class RekapDetailPage extends StatelessWidget {
  final Map<String, dynamic> absensiData;

  const RekapDetailPage({super.key, required this.absensiData});

  @override
  Widget build(BuildContext context) {
    initializeDateFormatting('id_ID', null); // inisialisasi locale
    final DateTime tanggal = (absensiData['tanggal'] as Timestamp).toDate();
    final Map<String, dynamic> kehadiran = Map<String, dynamic>.from(
      absensiData['kehadiran'],
    );

    // Hitung laporan kehadiran
    final hadir = kehadiran.values.where((v) => v == "Hadir").length;
    final izin = kehadiran.values.where((v) => v == "Izin").length;
    final alpa = kehadiran.values.where((v) => v == "Alpa").length;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB51D1D),
        title: const Text("Detail Rekap"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _info("Jenis Kegiatan", absensiData['jenis']),
            _info("Nama Kegiatan", absensiData['namaKegiatan']),
            _info(
              "Tanggal",
              DateFormat('dd MMMM yyyy', 'id_ID').format(tanggal),
            ),
            _info("Lokasi", absensiData['lokasi']),
            const Divider(thickness: 2), // tebal garis antara header & info

            const SizedBox(height: 10),
            const Text(
              "Daftar Kehadiran",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),

            Expanded(
              child: ListView(
                children: [
                  ...kehadiran.entries.map(
                    (e) => Card(
                      child: ListTile(
                        title: Text(e.key),
                        trailing: Text(
                          e.value,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: e.value == "Hadir"
                                ? Colors.green
                                : e.value == "Izin"
                                ? Colors.orange
                                : Colors.red,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(thickness: 1), // tipis antar daftar & laporan
                  const SizedBox(height: 6),
                  const Text(
                    "Laporan Kehadiran",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text("Hadir : $hadir orang"),
                  Text("Izin  : $izin orang"),
                  Text("Alpa  : $alpa orang"),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () => _generatePdf(context, hadir, izin, alpa),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                ),
                child: const Text("SIMPAN PDF"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text("$label : $value"),
    );
  }

  /// ===================== PDF =====================
  Future<void> _generatePdf(
    BuildContext context,
    int hadir,
    int izin,
    int alpa,
  ) async {
    try {
      final pdf = pw.Document();
      final logoData = await rootBundle.load('assets/images/logo_ikmm.png');
      final logo = pw.MemoryImage(logoData.buffer.asUint8List());

      final tanggal = (absensiData['tanggal'] as Timestamp).toDate();
      final kehadiran = Map<String, dynamic>.from(absensiData['kehadiran']);

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            // HEADER
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Image(logo, width: 60),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        "IKATAN KELUARGA MAHASISWA MERANGIN",
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.Text(
                        "UNIVERSITAS ISLAM NEGERI IMAM BONJOL PADANG",
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.Text(
                        "Alamat : Sungai Bangek, Hp: 082241647749",
                        style: pw.TextStyle(fontSize: 10),
                        textAlign: pw.TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 2), // tebal garis antara header & info
            pw.SizedBox(height: 6),

            // INFO KEGIATAN
            pw.Text("Jenis Kegiatan : ${absensiData['jenis']}"),
            pw.Text("Nama Kegiatan : ${absensiData['namaKegiatan']}"),
            pw.Text(
              "Tanggal : ${DateFormat('dd MMMM yyyy', 'id_ID').format(tanggal)}",
            ),
            pw.Text("Lokasi : ${absensiData['lokasi']}"),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 1), // tipis garis info -> daftar
            pw.SizedBox(height: 6),

            // DAFTAR KEHADIRAN
            pw.Text(
              "Daftar Kehadiran",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Table.fromTextArray(
              border: pw.TableBorder.all(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ["No", "Nama", "Kehadiran"],
              data: List.generate(kehadiran.length, (i) {
                final key = kehadiran.keys.elementAt(i);
                return [(i + 1).toString(), key, kehadiran[key]];
              }),
            ),
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 1),
            pw.SizedBox(height: 6),
            pw.Text(
              "Laporan Kehadiran",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text("Hadir : $hadir orang"),
            pw.Text("Izin  : $izin orang"),
            pw.Text("Alpa  : $alpa orang"),
          ],
        ),
      );

      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal membuat PDF: $e")));
    }
  }
}
