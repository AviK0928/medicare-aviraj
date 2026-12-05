import 'package:medicare_app/core/pdf/pdf_parts.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/lab/models/lab.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> downloadLabReportPdf(LabReport r) async {
  String d(DateTime? v) => v == null ? '-' : fullDate(v);
  final details = [
    if (r.age != null) '${r.age} yrs',
    if (r.gender.isNotEmpty) r.gender,
  ].join('  ·  ');
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pdfHeader(
            'Lab report #${r.bookingId}',
            'Report date: ${d(r.reportDate)}',
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pdfBlock('Patient', [
                  r.patientName,
                  if (details.isNotEmpty) details,
                ]),
              ),
              pw.Expanded(
                child: pdfBlock('Ordered by', [r.orderedBy ?? 'Self-booked']),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pdfTable(
            ['Test', 'Includes', 'Sample date', 'Report date'],
            [
              [r.testName, r.testDescription, d(r.sampleDate), d(r.reportDate)],
            ],
          ),
          if (r.remarks.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.Text(
              'Remarks',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(r.remarks),
          ],
        ],
      ),
    ),
  );
  await Printing.sharePdf(
    bytes: await doc.save(),
    filename: 'lab-report-${r.bookingId}.pdf',
  );
}
