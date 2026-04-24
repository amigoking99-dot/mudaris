// lib/services/export/export_service.dart
//
// Export a session's Q/A pairs to PDF (with embedded Arabic font) or TXT.
//
// PDF generation uses the `pdf` package with NotoNaskhArabic loaded from
// assets. We set `textDirection: TextDirection.rtl` on text widgets.
// The layout is deliberately simple: header (title + date) → for each
// question: "السؤال N" heading, question text, separator, "الإجابة:" ,
// answer text, spacer.

import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/models.dart';

enum ExportFormat { pdf, txt }

class ExportService {
  Future<File> export({
    required Session session,
    required ExportFormat format,
  }) async {
    switch (format) {
      case ExportFormat.pdf:
        return _exportPdf(session);
      case ExportFormat.txt:
        return _exportTxt(session);
    }
  }

  Future<File> _exportTxt(Session session) async {
    final buf = StringBuffer()
      ..writeln(session.title)
      ..writeln('التاريخ: ${DateFormat('yyyy-MM-dd HH:mm').format(session.createdAt)}')
      ..writeln('—' * 40);

    for (final q in session.questions) {
      buf
        ..writeln('السؤال ${q.index}:')
        ..writeln(q.displayText)
        ..writeln('الإجابة:')
        ..writeln(q.answer?.text.isNotEmpty == true ? q.answer!.text : '(لم يُجَب)')
        ..writeln('—' * 40);
    }

    final dir = await _exportDir(session.id);
    final file = File('${dir.path}/answers_${_ts()}.txt');
    await file.writeAsString(buf.toString());
    return file;
  }

  Future<File> _exportPdf(Session session) async {
    final fontRegular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf'),
    );
    final fontBold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoNaskhArabic-Bold.ttf'),
    );

    final doc = pw.Document(
      title: session.title,
      theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(36),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              session.title,
              style: pw.TextStyle(font: fontBold, fontSize: 22),
              textDirection: pw.TextDirection.rtl,
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'التاريخ: ${DateFormat('yyyy-MM-dd HH:mm').format(session.createdAt)}',
              style: pw.TextStyle(font: fontRegular, fontSize: 12, color: PdfColors.grey700),
              textDirection: pw.TextDirection.rtl,
            ),
            pw.Divider(thickness: 0.8, color: PdfColors.grey400),
          ],
        ),
        build: (ctx) => [
          for (final q in session.questions) _questionBlock(q, fontRegular, fontBold),
        ],
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.center,
          child: pw.Text(
            'مُدَرِّس — صفحة ${ctx.pageNumber} / ${ctx.pagesCount}',
            style: pw.TextStyle(font: fontRegular, fontSize: 10, color: PdfColors.grey600),
            textDirection: pw.TextDirection.rtl,
          ),
        ),
      ),
    );

    final dir = await _exportDir(session.id);
    final file = File('${dir.path}/answers_${_ts()}.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  pw.Widget _questionBlock(Question q, pw.Font fontRegular, pw.Font fontBold) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 0.8),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            'السؤال ${q.index}',
            style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.blue900),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            q.displayText,
            style: pw.TextStyle(font: fontRegular, fontSize: 13, lineSpacing: 3),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'الإجابة:',
            style: pw.TextStyle(font: fontBold, fontSize: 14),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            (q.answer?.text.isNotEmpty ?? false) ? q.answer!.text : '(لم يُجَب)',
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 13,
              lineSpacing: 3,
              color: (q.answer?.text.isNotEmpty ?? false) ? PdfColors.black : PdfColors.grey600,
            ),
            textDirection: pw.TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Future<Directory> _exportDir(String sessionId) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/sessions/$sessionId/exports');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _ts() => DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
}
