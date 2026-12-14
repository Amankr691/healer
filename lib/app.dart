import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'router.dart';

/// Root widget configuring Material 3 theme and GoRouter navigation.
class HealerApp extends StatefulWidget {
  const HealerApp({super.key});

  @override
  State<HealerApp> createState() => _HealerAppState();
}

class _HealerAppState extends State<HealerApp> {
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Create the router once so auth state updates trigger redirects without resetting history.
    _router ??= createAppRouter(context.read<AuthProvider>());
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router!,
    );
  }
}
