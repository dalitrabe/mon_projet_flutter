import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';  // ← مهم جدًا
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

// للويب فقط
import 'dart:html' as html;

class VictoryFinalScreen extends StatefulWidget {
  const VictoryFinalScreen({super.key});
  @override
  State<VictoryFinalScreen> createState() => _VictoryFinalScreenState();
}

class _VictoryFinalScreenState extends State<VictoryFinalScreen> {
  Future<void> _downloadCertificate() async {
    final pdf = pw.Document();

    final trophyAsset = await rootBundle.load('assets/images/trophy.png');
    final trophyImage = pw.MemoryImage(trophyAsset.buffer.asUint8List());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(60),
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text('شهادة تخرج بيئية',
                    style: pw.TextStyle(fontSize: 50, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
                pw.SizedBox(height: 40),
                pw.Text('تم منح هذه الشهادة إلى', style: const pw.TextStyle(fontSize: 28)),
                pw.SizedBox(height: 25),
                pw.Text('البطل البيئي',
                    style: pw.TextStyle(fontSize: 44, fontWeight: pw.FontWeight.bold, color: PdfColors.green700)),
                pw.SizedBox(height: 40),
                pw.Text('لإكماله بنجاح جميع مراحل لعبة\n"النفايات على الشاطئ"',
                    textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 26)),
                pw.SizedBox(height: 50),
                pw.Text('التاريخ: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                    style: const pw.TextStyle(fontSize: 24)),
                pw.SizedBox(height: 60),
                pw.Image(trophyImage, width: 200, height: 200),
                pw.SizedBox(height: 40),
                pw.Text('معاً من أجل كوكب أخضر', style: const pw.TextStyle(fontSize: 22)),
              ],
            ),
          );
        },
      ),
    );

    try {
      final bytes = await pdf.save();
      final fileName = "شهادة_البطل_البيئي_${DateTime.now().millisecondsSinceEpoch}.pdf";

      // الحل الصحيح والمضمون للويب
      if (kIsWeb) {
        final blob = html.Blob([bytes], 'application/pdf');
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute("download", fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحميل الشهادة بنجاح!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 4),
        ),
      );

      // فتح الـ PDF تلقائيًا (يعمل على الويب والموبايل)
      await Printing.layoutPdf(onLayout: (_) => bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _btn({required IconData icon, required String text, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        width: 320,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 28),
          label: Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.black87,
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: const Text('مبروك الفوز!', style: TextStyle(color: Colors.black87)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: 130,
                height: 130,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)]),
                ),
                child: const Icon(Icons.emoji_events, size: 80, color: Colors.white),
              ),
              const SizedBox(height: 30),
              const Text('أحسنت! أنهيت اللعبة بنجاح',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 60),
              _btn(icon: Icons.picture_as_pdf, text: 'تحميل الشهادة PDF', onTap: _downloadCertificate),
              _btn(icon: Icons.share, text: 'مشاركة الإنجاز', onTap: () => Share.share('فزت في لعبة النفايات على الشاطئ!')),
              _btn(icon: Icons.home, text: 'العودة للقائمة', onTap: () => Navigator.popUntil(context, (r) => r.isFirst)),
            ],
          ),
        ),
      ),
    );
  }
}