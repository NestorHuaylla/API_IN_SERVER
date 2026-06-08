import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:final_app/app.dart';
import 'package:final_app/core/constants/app_strings.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    // Build our app wrapped in ProviderScope (required by Riverpod)
    await tester.pumpWidget(const ProviderScope(child: App()));

    expect(find.text(AppStrings.appName), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.onboardingTitle1), findsOneWidget);
  });
}
