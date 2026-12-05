import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/app.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(const MediCareApp());
    expect(find.text('MediCare'), findsOneWidget);
  });
}
