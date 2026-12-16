import 'package:flutter/material.dart';

import '../../../core/auth/local_auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gymcore_logo.dart';

class OwnerSetupPage extends StatefulWidget {
  final LocalAuthService authService;
  final VoidCallback onFinished;

  const OwnerSetupPage({
    super.key,
    required this.authService,
    required this.onFinished,
  });

  @override
  State<OwnerSetupPage> createState() =>
      _OwnerSetupPageState();
}

class _OwnerSetupPageState
    extends State<OwnerSetupPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullName =
      TextEditingController();

  final _username =
      TextEditingController();

  final _email =
      TextEditingController();

  final _password =
      TextEditingController();

  final _confirmPassword =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _saving = false;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await widget.authService.createOwner(
        fullName: _fullName.text,
        username: _username.text,
        email: _email.text,
        password: _password.text,
      );

      if (mounted) {
        widget.onFinished();
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo crear la cuenta: $error',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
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
                            'Primero crea tu\ncuenta propietaria.',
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
                            'Esta cuenta tendrá acceso total al gimnasio. Después configurarás nombre, logo, colores, planes y métodos de pago.',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme
                                  .mutedText(context),
                              height: 1.5,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Rol inicial · OWNER',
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
                          maxWidth: 480,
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
                                    child: GymCoreLogo(
                                      size: 48,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 24,
                                  ),
                                ],
                                Text(
                                  'Crear cuenta del propietario',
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
                                  'Será la primera cuenta administradora de GymCore.',
                                  style: TextStyle(
                                    color:
                                        AppTheme.mutedText(
                                      context,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller: _fullName,
                                  textInputAction:
                                      TextInputAction.next,
                                  decoration:
                                      const InputDecoration(
                                    labelText:
                                        'Nombre completo',
                                    prefixIcon: Icon(
                                      Icons
                                          .badge_outlined,
                                    ),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '')
                                            .trim()
                                            .length <
                                        2) {
                                      return 'Escribe tu nombre.';
                                    }

                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _username,
                                  textInputAction:
                                      TextInputAction.next,
                                  autocorrect: false,
                                  decoration:
                                      const InputDecoration(
                                    labelText:
                                        'Nombre de usuario',
                                    prefixIcon: Icon(
                                      Icons
                                          .person_outline_rounded,
                                    ),
                                    helperText:
                                        'Ejemplo: manuel o admin',
                                  ),
                                  validator: (value) {
                                    final text =
                                        (value ?? '')
                                            .trim();

                                    if (text.length < 3) {
                                      return 'Usa al menos 3 caracteres.';
                                    }

                                    if (!RegExp(
                                      r'^[a-zA-Z0-9._-]+$',
                                    ).hasMatch(text)) {
                                      return 'Solo letras, números, punto, guion y guion bajo.';
                                    }

                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _email,
                                  textInputAction:
                                      TextInputAction.next,
                                  keyboardType:
                                      TextInputType
                                          .emailAddress,
                                  autocorrect: false,
                                  decoration:
                                      const InputDecoration(
                                    labelText:
                                        'Correo (opcional)',
                                    prefixIcon: Icon(
                                      Icons
                                          .mail_outline_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    final text =
                                        (value ?? '')
                                            .trim();

                                    if (text.isEmpty) {
                                      return null;
                                    }

                                    if (!text.contains('@') ||
                                        !text.contains('.')) {
                                      return 'Correo no válido.';
                                    }

                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _password,
                                  obscureText:
                                      _obscurePassword,
                                  textInputAction:
                                      TextInputAction.next,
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
                                          _obscurePassword =
                                              !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons
                                                .visibility_outlined
                                            : Icons
                                                .visibility_off_outlined,
                                      ),
                                    ),
                                    helperText:
                                        'Mínimo 8 caracteres.',
                                  ),
                                  validator: (value) {
                                    if ((value ?? '')
                                            .length <
                                        8) {
                                      return 'La contraseña debe tener al menos 8 caracteres.';
                                    }

                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller:
                                      _confirmPassword,
                                  obscureText:
                                      _obscureConfirm,
                                  onFieldSubmitted:
                                      (_) => _submit(),
                                  decoration:
                                      InputDecoration(
                                    labelText:
                                        'Confirmar contraseña',
                                    prefixIcon:
                                        const Icon(
                                      Icons
                                          .verified_user_outlined,
                                    ),
                                    suffixIcon:
                                        IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscureConfirm =
                                              !_obscureConfirm;
                                        });
                                      },
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons
                                                .visibility_outlined
                                            : Icons
                                                .visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value !=
                                        _password.text) {
                                      return 'Las contraseñas no coinciden.';
                                    }

                                    return null;
                                  },
                                ),
                                const SizedBox(height: 22),
                                FilledButton.icon(
                                  onPressed:
                                      _saving ? null : _submit,
                                  icon: _saving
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
                                              .arrow_forward_rounded,
                                        ),
                                  label: Text(
                                    _saving
                                        ? 'Creando cuenta...'
                                        : 'Crear cuenta y continuar',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'La contraseña no se guarda en texto plano. GymCore almacena un hash con sal individual.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color:
                                        AppTheme.faintText(
                                      context,
                                    ),
                                    fontSize: 12,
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
