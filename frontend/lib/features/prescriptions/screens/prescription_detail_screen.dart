import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/router/nav_items.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/lab/widgets/book_lab_test_dialog.dart';
import 'package:medicare_app/features/pharmacy/cart_provider.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';
import 'package:medicare_app/features/prescriptions/prescription_repository.dart';
import 'package:medicare_app/features/prescriptions/rx_pdf.dart';
import 'package:provider/provider.dart';

class PrescriptionDetailScreen extends StatefulWidget {
  const PrescriptionDetailScreen({super.key, required this.prescriptionId});

  final int prescriptionId;

  @override
  State<PrescriptionDetailScreen> createState() =>
      _PrescriptionDetailScreenState();
}

class _PrescriptionDetailScreenState extends State<PrescriptionDetailScreen> {
  late final _repo = context.read<PrescriptionRepository>();
  late final _role = context.read<AuthProvider>().user!.role;
  late final _base = navItemsFor(_role).first.path;
  Prescription? _rx;
  String? _error;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _rx = null;
      _error = null;
    });
    try {
      final rx = await _repo.byId(widget.prescriptionId);
      if (mounted) setState(() => _rx = rx);
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _edit(Prescription rx) async {
    await context.push('$_base/appointments/${rx.appointmentId}/prescription');
    if (mounted) _load();
  }

  Future<void> _download(Prescription rx) async {
    setState(() => _downloading = true);
    try {
      await downloadPrescriptionPdf(rx);
    } catch (_) {
      if (mounted) showToast(context, 'Could not create the PDF', error: true);
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _orderLab(Prescription rx) async {
    final ok = await showBookLabTest(
      context,
      patientId: rx.patientId,
      patientName: rx.patientName,
    );
    if (ok && mounted) {
      showToast(context, 'Lab test ordered for ${rx.patientName}');
    }
  }

  Future<void> _order(Prescription rx) async {
    final lines = [
      for (final i in rx.items)
        if (i.orderable)
          CartLine(
            medicineId: i.medicineId,
            name: i.medicineName,
            price: i.price,
            qty: i.quantity.clamp(1, CartProvider.maxQty),
          ),
    ];
    if (lines.isEmpty) {
      showToast(
        context,
        'None of these medicines can be ordered right now',
        error: true,
      );
      return;
    }
    final cart = context.read<CartProvider>();
    if (!cart.isEmpty && cart.prescriptionId != rx.id) {
      final ok = await confirmDialog(
        context,
        title: 'Replace cart?',
        message:
            'Your cart has ${cart.count} item(s). They will be replaced '
            'with the medicines from this prescription.',
        confirmLabel: 'Replace',
      );
      if (!ok || !mounted) return;
    }
    cart.replaceWith(lines, prescriptionId: rx.id);
    final skipped = rx.items.length - lines.length;
    if (skipped > 0) {
      showToast(context, '$skipped unavailable medicine(s) left out');
    }
    context.push('/patient/pharmacy/cart');
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    final rx = _rx;
    if (rx == null) return const LoadingView();
    final text = Theme.of(context).textTheme;
    final canEdit = _role == Role.doctor || _role == Role.admin;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - 900) / 2);
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: side, vertical: 16),
          children: [
            Text('Prescription #${rx.id}', style: text.headlineSmall),
            Text('Visit on ${fullDate(rx.visitDate)}', style: text.bodyMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _downloading ? null : () => _download(rx),
                  icon: const Icon(Icons.download),
                  label: const Text('Download PDF'),
                ),
                if (_role == Role.patient)
                  FilledButton.tonalIcon(
                    onPressed: () => _order(rx),
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Order medicines'),
                  ),
                if (canEdit) ...[
                  OutlinedButton.icon(
                    onPressed: () => _edit(rx),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _orderLab(rx),
                    icon: const Icon(Icons.science_outlined),
                    label: const Text('Order lab test'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 32,
                  runSpacing: 16,
                  children: [
                    _info('Doctor', [
                      rx.doctorName,
                      rx.specialization,
                      if (rx.qualifications.isNotEmpty) rx.qualifications,
                    ]),
                    _info('Patient', [
                      rx.patientName,
                      if (rx.patientDetails.isNotEmpty) rx.patientDetails,
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Medicines', style: text.titleMedium),
            const SizedBox(height: 8),
            for (final item in rx.items)
              Card(
                child: ListTile(
                  title: Text(item.medicineName),
                  subtitle: Text(
                    '${item.dose}  ·  ${item.frequency}  ·  ${item.duration}',
                  ),
                  trailing: Text('Qty ${item.quantity}'),
                ),
              ),
            if (rx.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Advice', style: text.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(rx.notes),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _info(String label, List<String> lines) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, line) in lines.indexed)
            Text(line, style: i == 0 ? theme.textTheme.titleMedium : null),
        ],
      ),
    );
  }
}
