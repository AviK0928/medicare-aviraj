import 'package:material_ui/material_ui.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child, this.side});

  final Widget child;
  final Widget? side;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final form = Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: child,
      ),
    );
    if (wide) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 2, child: _BrandPanel(side: side)),
            Expanded(
              flex: 3,
              child: Center(child: SingleChildScrollView(child: form)),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _BrandPanel(side: side),
            Center(child: form),
          ],
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({this.side});

  final Widget? side;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final onPrimary = TextStyle(color: scheme.onPrimary);
    return Container(
      width: double.infinity,
      color: scheme.primary,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '+ MediCare',
            style: text.titleLarge
                ?.merge(onPrimary)
                .copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'Your health, organised.',
            style: text.headlineMedium?.merge(onPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Appointments, prescriptions and medicines in one place.',
            style: text.bodyMedium?.merge(onPrimary),
          ),
          if (side != null) ...[const SizedBox(height: 32), side!],
        ],
      ),
    );
  }
}
