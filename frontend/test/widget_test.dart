import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/app.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/router/app_router.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('app starts on the splash screen', (tester) async {
    final auth = AuthProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: MediCareApp(router: buildRouter(auth)),
      ),
    );
    expect(find.text('MediCare'), findsOneWidget);
  });
}
