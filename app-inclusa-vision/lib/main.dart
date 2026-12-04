import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/accessibility_provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/favorites_provider.dart';
import 'core/theme/app_colors.dart';
import 'core/services/tts_route_observer.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/bus_search/bus_search_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/accessibility/accessibility_screen.dart';
import 'features/help/help_screen.dart';
import 'features/profile/profile_screen.dart';

/// RouteObserver global — usado pelo DashboardScreen para detectar retorno de foco.
final RouteObserver<ModalRoute<void>> appRouteObserver = RouteObserver<ModalRoute<void>>();


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orienta o app somente em modo retrato
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccessibilityProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: const AccessiBusApp(),
    ),
  );
}

class AccessiBusApp extends StatelessWidget {
  const AccessiBusApp({super.key});

  // Observer singleton — para o TTS em qualquer navegação
  static final _ttsObserver = TtsRouteObserver();

  @override
  Widget build(BuildContext context) {
    final acc = context.watch<AccessibilityProvider>();

    return MediaQuery(
      // Respeita a escala de fonte do sistema OU usa escala do provider
      data: MediaQuery.of(context).copyWith(
        textScaler: acc.largeFonts
            ? const TextScaler.linear(1.3)
            : TextScaler.noScaling,
      ),
      child: MaterialApp(
        title: 'Inclusa Vision',
        debugShowCheckedModeBanner: false,

        // Observers: para TTS + detecta retorno de foco no Dashboard
        navigatorObservers: [_ttsObserver, appRouteObserver],

        // Temas
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: acc.themeMode,

        // Rota inicial
        initialRoute: '/login',

        // Rotas nomeadas
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/': (_) => const _AuthGuard(child: DashboardScreen()),
          '/bus-search': (_) => const _AuthGuard(child: BusSearchScreen()),
          '/favorites': (_) => const _AuthGuard(child: FavoritesScreen()),
          '/accessibility': (_) => const _AuthGuard(child: AccessibilityScreen()),
          '/help': (_) => const _AuthGuard(child: HelpScreen()),
          '/profile': (_) => const _AuthGuard(child: ProfileScreen()),
        },

        // Animação de transição suave entre rotas
        onGenerateRoute: (settings) {
          final routes = <String, WidgetBuilder>{
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/': (_) => const _AuthGuard(child: DashboardScreen()),
            '/bus-search': (_) => const _AuthGuard(child: BusSearchScreen()),
            '/favorites': (_) => const _AuthGuard(child: FavoritesScreen()),
            '/accessibility': (_) => const _AuthGuard(child: AccessibilityScreen()),
            '/help': (_) => const _AuthGuard(child: HelpScreen()),
            '/profile': (_) => const _AuthGuard(child: ProfileScreen()),
          };
          final builder = routes[settings.name];
          if (builder != null) {
            return PageRouteBuilder(
              settings: settings,
              pageBuilder: (ctx, _, __) => builder(ctx),
              transitionsBuilder: (_, anim, __, child) => FadeTransition(
                opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
                child: child,
              ),
              transitionDuration: const Duration(milliseconds: 280),
            );
          }
          return null;
        },
      ),
    );
  }
}

/// Guard que redireciona para login se não autenticado
class _AuthGuard extends StatelessWidget {
  final Widget child;
  const _AuthGuard({required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Aguardando checar sessão
    if (auth.status == AuthStatus.initial) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: kPrimary),
              SizedBox(height: 16),
              Text('Carregando Inclusa Vision...'),
            ],
          ),
        ),
      );
    }

    // Não autenticado → Login
    if (auth.status == AuthStatus.unauthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const SizedBox.shrink();
    }

    return child;
  }
}
