import 'package:flutter/material.dart';

import 'core/auth/local_auth_service.dart';
import 'core/database/app_database.dart';
import 'core/database/models/local_user.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/owner_setup_page.dart';
import 'features/setup/presentation/setup_wizard_page.dart';
import 'features/shell/presentation/home_shell.dart';

class GymCoreApp extends StatefulWidget {
  final AppDatabase database;
  final ThemeController themeController;

  const GymCoreApp({
    super.key,
    required this.database,
    required this.themeController,
  });

  @override
  State<GymCoreApp> createState() =>
      _GymCoreAppState();
}

class _GymCoreAppState
    extends State<GymCoreApp> {
  late final LocalAuthService _authService;

  bool? _hasOwner;
  bool? _configured;
  LocalUser? _currentUser;

  @override
  void initState() {
    super.initState();

    _authService = LocalAuthService(
      database: widget.database,
    );

    widget.themeController
        .addListener(_refreshTheme);

    _loadState();
  }

  @override
  void dispose() {
    widget.themeController
        .removeListener(_refreshTheme);

    super.dispose();
  }

  Future<void> _loadState() async {
    final hasOwner =
        await widget.database.hasOwnerAccount;

    final configured =
        await widget.database.isConfigured;

    if (!mounted) {
      return;
    }

    setState(() {
      _hasOwner = hasOwner;
      _configured = configured;
    });
  }

  void _refreshTheme() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller =
        widget.themeController;

    return MaterialApp(
      title: 'GymCore',
      debugShowCheckedModeBanner: false,
      themeMode:
          controller.materialThemeMode,
      theme: AppTheme.build(
        brightness: Brightness.light,
        seedColor:
            controller.preset.seedColor,
      ),
      darkTheme: AppTheme.build(
        brightness: Brightness.dark,
        seedColor:
            controller.preset.seedColor,
      ),
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_hasOwner == null ||
        _configured == null) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    // Production first-run order:
    // 1) Create OWNER account.
    // 2) Configure the gym.
    // 3) Log in.
    if (!_hasOwner!) {
      return OwnerSetupPage(
        authService: _authService,
        onFinished: () {
          setState(() {
            _hasOwner = true;
          });
        },
      );
    }

    if (!_configured!) {
      return SetupWizardPage(
        database: widget.database,
        themeController:
            widget.themeController,
        onFinished: () async {
          setState(() {
            _configured = true;
          });
        },
      );
    }

    if (_currentUser == null) {
      return LoginPage(
        authService: _authService,
        onLogin: (user) {
          setState(() {
            _currentUser = user;
          });
        },
      );
    }

    return HomeShell(
      currentUser: _currentUser!,
      onLogout: () {
        setState(() {
          _currentUser = null;
        });
      },
      database: widget.database,
      themeController:
          widget.themeController,
    );
  }
}
