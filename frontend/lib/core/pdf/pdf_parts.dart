import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

final pdfBrand = PdfColor.fromInt(0xFF0F766E);

pw.Widget pdfHeader(String title, String subtitle) {
  return pw.Column(
    children: [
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
                  color: pdfBrand,
                ),
              ),
              pw.Text('Smart Hospital & Pharmacy'),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(subtitle),
            ],
          ),
        ],
      ),
      pw.Divider(color: pdfBrand, thickness: 2),
    ],
  );
}

pw.Widget pdfBlock(String label, List<String> lines) {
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

pw.Widget pdfTable(
  List<String> headers,
  List<List<String>> rows, {
  Map<int, pw.AlignmentGeometry> align = const {},
}) {
  return pw.TableHelper.fromTextArray(
    headers: headers,
    data: rows,
    headerStyle: pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    ),
    headerDecoration: pw.BoxDecoration(color: pdfBrand),
    cellAlignments: align,
    border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
    cellPadding: const pw.EdgeInsets.all(6),
  );
}
