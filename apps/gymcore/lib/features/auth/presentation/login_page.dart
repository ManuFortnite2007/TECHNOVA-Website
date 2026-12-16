import 'package:flutter/material.dart';

import '../../../core/auth/local_auth_service.dart';
import '../../../core/database/models/local_user.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gymcore_logo.dart';

class LoginPage extends StatefulWidget {
  final LocalAuthService authService;
  final ValueChanged<LocalUser> onLogin;

  const LoginPage({
    super.key,
    required this.authService,
    required this.onLogin,
  });

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _identifier =
      TextEditingController();

  final _password =
      TextEditingController();

  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final user =
          await widget.authService.login(
        identifier: _identifier.text,
        password: _password.text,
      );

      if (mounted) {
        widget.onLogin(user);
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(error.message),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary =
        Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (
            context,
            constraints,
          ) {
            final wide =
                constraints.maxWidth >= 900;

            return Row(
              children: [
                if (wide)
                  Expanded(
                    child: Container(
                      padding:
                          const EdgeInsets.all(48),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            primary.withAlpha(58),
                            Theme.of(context)
                                .scaffoldBackgroundColor,
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const GymCoreLogo(
                            size: 52,
                          ),
                          const Spacer(),
                          Text(
                            'Todo tu gimnasio,\nen un solo lugar.',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  fontWeight:
                                      FontWeight.w900,
                                  height: 1.06,
                                ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Acceso seguro y operación local incluso cuando no haya Internet.',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme
                                  .mutedText(context),
                              height: 1.5,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'GymCore · Offline first',
                            style: TextStyle(
                              color: AppTheme
                                  .faintText(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.all(28),
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(
                          maxWidth: 430,
                        ),
                        child: Container(
                          padding:
                              const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color:
                                AppTheme.surface(context),
                            borderRadius:
                                BorderRadius.circular(24),
                            border: Border.all(
                              color:
                                  AppTheme.border(context),
                            ),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .stretch,
                              children: [
                                if (!wide) ...[
                                  const Center(
                                    child:
                                        GymCoreLogo(
                                      size: 48,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 26,
                                  ),
                                ],
                                Text(
                                  'Iniciar sesión',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight:
                                            FontWeight.w900,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Usa tu usuario o correo.',
                                  style: TextStyle(
                                    color:
                                        AppTheme.mutedText(
                                      context,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller:
                                      _identifier,
                                  textInputAction:
                                      TextInputAction.next,
                                  autocorrect: false,
                                  decoration:
                                      const InputDecoration(
                                    labelText:
                                        'Usuario o correo',
                                    prefixIcon: Icon(
                                      Icons
                                          .person_outline_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    return (value ?? '')
                                            .trim()
                                            .isEmpty
                                        ? 'Escribe tu usuario o correo.'
                                        : null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller:
                                      _password,
                                  obscureText:
                                      _obscure,
                                  onFieldSubmitted:
                                      (_) => _submit(),
                                  decoration:
                                      InputDecoration(
                                    labelText:
                                        'Contraseña',
                                    prefixIcon:
                                        const Icon(
                                      Icons
                                          .lock_outline_rounded,
                                    ),
                                    suffixIcon:
                                        IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscure =
                                              !_obscure;
                                        });
                                      },
                                      icon: Icon(
                                        _obscure
                                            ? Icons
                                                .visibility_outlined
                                            : Icons
                                                .visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    return (value ?? '')
                                            .isEmpty
                                        ? 'Escribe tu contraseña.'
                                        : null;
                                  },
                                ),
                                const SizedBox(height: 22),
                                FilledButton.icon(
                                  onPressed:
                                      _loading
                                          ? null
                                          : _submit,
                                  icon: _loading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons
                                              .login_rounded,
                                        ),
                                  label: Text(
                                    _loading
                                        ? 'Verificando...'
                                        : 'Entrar a GymCore',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
