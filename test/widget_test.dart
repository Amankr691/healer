import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healer_app/core/theme/app_theme.dart';
import 'package:healer_app/core/utils/validators.dart';
import 'package:healer_app/features/auth/splash_screen.dart';

void main() {
  test('Validators catch invalid email and short password', () {
    expect(Validators.email('not-an-email'), isNotNull);
    expect(Validators.email('student@college.edu'), isNull);
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('secret123'), isNull);
    expect(Validators.confirmPassword('abc', 'xyz'), isNotNull);
    expect(Validators.confirmPassword('secret123', 'secret123'), isNull);
  });

  testWidgets('SplashScreen renders Healer branding', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );

    expect(find.text('Healer'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
