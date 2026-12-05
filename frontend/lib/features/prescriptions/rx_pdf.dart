import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

final _brand = PdfColor.fromInt(0xFF0F766E);

Future<void> downloadPrescriptionPdf(Prescription rx) async {
  final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'MediCare',
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    color: _brand,
                  ),
                ),
                pw.Text('Smart Hospital & Pharmacy'),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('Prescription #${rx.id}', style: bold),
                pw.Text('Visit date: ${fullDate(rx.visitDate)}'),
              ],
            ),
          ],
        ),
        pw.Divider(color: _brand, thickness: 2),
        pw.SizedBox(height: 8),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: _block('Doctor', [
                rx.doctorName,
                rx.specialization,
                if (rx.qualifications.isNotEmpty) rx.qualifications,
              ]),
            ),
            pw.Expanded(
              child: _block('Patient', [
                rx.patientName,
                if (rx.patientDetails.isNotEmpty) rx.patientDetails,
              ]),
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text(
          'Rx',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: ['#', 'Medicine', 'Dose', 'Frequency', 'Duration', 'Qty'],
          data: [
            for (final (i, item) in rx.items.indexed)
              [
                '${i + 1}',
                item.medicineName,
                item.dose,
                item.frequency,
                item.duration,
                '${item.quantity}',
              ],
          ],
          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          headerDecoration: pw.BoxDecoration(color: _brand),
          cellAlignments: {0: pw.Alignment.center, 5: pw.Alignment.center},
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          cellPadding: const pw.EdgeInsets.all(6),
        ),
        if (rx.notes.isNotEmpty) ...[
          pw.SizedBox(height: 20),
          pw.Text('Advice', style: bold),
          pw.SizedBox(height: 4),
          pw.Text(rx.notes),
        ],
        pw.SizedBox(height: 48),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Column(
            children: [
              pw.Container(width: 160, height: 0.8, color: PdfColors.grey700),
              pw.SizedBox(height: 4),
              pw.Text(rx.doctorName),
            ],
          ),
        ),
      ],
    ),
  );
  await Printing.sharePdf(
    bytes: await doc.save(),
    filename: 'prescription-${rx.id}.pdf',
  );
}

pw.Widget _block(String label, List<String> lines) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        label.toUpperCase(),
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
      ),
      pw.SizedBox(height: 2),
      for (final (i, line) in lines.indexed)
        pw.Text(
          line,
          style: i == 0 ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null,
        ),
    ],
  );
}
