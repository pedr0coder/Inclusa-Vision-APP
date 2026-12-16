import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:accessibus/core/providers/accessibility_provider.dart';
import 'package:accessibus/core/providers/auth_provider.dart';
import 'package:accessibus/core/providers/favorites_provider.dart';
import 'package:accessibus/main.dart';

void main() {
  testWidgets('app abre na tela de login', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AccessibilityProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ],
        child: const AccessiBusApp(),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Inclusa'), findsWidgets);
  });
}
