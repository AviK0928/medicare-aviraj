import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/app.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const MediCareApp(),
      ),
    );
    expect(find.text('MediCare'), findsOneWidget);
  });
}
