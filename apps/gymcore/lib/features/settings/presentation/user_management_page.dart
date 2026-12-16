import 'package:flutter/material.dart';

import '../../../core/auth/app_permissions.dart';
import '../../../core/auth/user_management_service.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/models/local_user.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_header.dart';

class UserManagementPage extends StatefulWidget {
  final AppDatabase database;
  final LocalUser currentUser;

  const UserManagementPage({
    super.key,
    required this.database,
    required this.currentUser,
  });

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  late final UserManagementService _service;
  bool _loading = true;
  List<LocalUser> _users = [];

  @override
  void initState() {
    super.initState();
    _service = UserManagementService(
      database: widget.database,
      actor: widget.currentUser,
    );
    _load();
  }

  Future<void> _load() async {
    try {
      final users = await _service.listUsers();
      if (!mounted) return;
      setState(() {
        _users = users;
        _loading = false;
      });
    } on UserManagementException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack(error.message);
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _openEditor([LocalUser? user]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UserEditorPage(
          database: widget.database,
          currentUser: widget.currentUser,
          user: user,
        ),
      ),
    );

    if (changed == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Personal y permisos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Crear empleado'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 100),
        children: [
          const PageHeader(
            title: 'Personal',
            subtitle:
                'Crea cuentas y decide qué puede hacer cada persona dentro de GymCore.',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'OWNER siempre conserva acceso total. Administrador, Recepción y Vendedor son plantillas: los permisos se pueden modificar por cada cuenta.',
            ),
          ),
          const SizedBox(height: 18),
          for (final user in _users)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: AppTheme.surface(context),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openEditor(user),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.border(context)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          child: Icon(
                            user.role == GymCoreRole.owner
                                ? Icons.verified_user_rounded
                                : Icons.person_rounded,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '@${user.username} · ${GymCoreRole.label(user.role)}',
                                style: TextStyle(
                                  color: AppTheme.mutedText(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!user.active)
                          const Chip(label: Text('Inactivo'))
                        else if (user.role == GymCoreRole.owner)
                          const Chip(label: Text('Protegido')),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class UserEditorPage extends StatefulWidget {
  final AppDatabase database;
  final LocalUser currentUser;
  final LocalUser? user;

  const UserEditorPage({
    super.key,
    required this.database,
    required this.currentUser,
    this.user,
  });

  @override
  State<UserEditorPage> createState() => _UserEditorPageState();
}

class _UserEditorPageState extends State<UserEditorPage> {
  late final UserManagementService _service;
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _active = true;
  bool _loading = false;
  bool _saving = false;
  String _role = GymCoreRole.receptionist;
  Set<String> _permissions = {};

  bool get _editing => widget.user != null;
  bool get _owner => widget.user?.role == GymCoreRole.owner;

  @override
  void initState() {
    super.initState();
    _service = UserManagementService(
      database: widget.database,
      actor: widget.currentUser,
    );

    final user = widget.user;
    if (user == null) {
      _permissions = GymCoreRole.defaultPermissions(_role);
    } else {
      _fullName.text = user.fullName;
      _username.text = user.username;
      _email.text = user.email ?? '';
      _active = user.active;
      _role = user.role;
      _loading = true;
      _loadPermissions();
    }
  }

  Future<void> _loadPermissions() async {
    final user = widget.user;
    if (user == null) return;

    final permissions = await _service.permissionsFor(user);
    if (!mounted) return;
    setState(() {
      _permissions = permissions;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _selectRole(String role) {
    setState(() {
      _role = role;
      _permissions = GymCoreRole.defaultPermissions(role);
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      if (_editing) {
        await _service.updateEmployee(
          user: widget.user!,
          fullName: _fullName.text,
          username: _username.text,
          email: _email.text,
          role: _role,
          active: _active,
          permissions: _permissions,
        );
      } else {
        await _service.createEmployee(
          fullName: _fullName.text,
          username: _username.text,
          email: _email.text,
          password: _password.text,
          role: _role,
          permissions: _permissions,
        );
      }

      if (mounted) Navigator.of(context).pop(true);
    } on UserManagementException catch (error) {
      _snack(error.message);
    } catch (error) {
      _snack('No se pudo guardar la cuenta: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetPassword() async {
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) =>
          const _PasswordResetDialog(),
    );

    if (!mounted || password == null) {
      return;
    }

    try {
      await _service.resetPassword(
        user: widget.user!,
        newPassword: password,
      );

      if (!mounted) {
        return;
      }

      _snack('Contraseña actualizada.');
    } on UserManagementException catch (error) {
      if (!mounted) {
        return;
      }

      _snack(error.message);
    } catch (error) {
      if (!mounted) {
        return;
      }

      _snack(
        'No se pudo cambiar la contraseña: $error',
      );
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _owner
              ? 'Cuenta propietaria'
              : _editing
                  ? 'Editar empleado'
                  : 'Nuevo empleado',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _owner ? _ownerView() : _editorView(),
          ),
        ),
      ),
    );
  }

  Widget _ownerView() {
    final user = widget.user!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            'La cuenta OWNER tiene acceso total y está protegida: no se puede desactivar ni cambiar a un rol de empleado.',
          ),
        ),
        const SizedBox(height: 20),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(user.fullName),
          subtitle: Text('@${user.username}\n${user.email ?? 'Sin correo'}'),
          isThreeLine: true,
        ),
        const SizedBox(height: 10),
        const Text(
          'Permisos: todos',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final permission in AppPermissions.all)
              Chip(label: Text(permission.label)),
          ],
        ),
        const SizedBox(height: 22),
        if (widget.currentUser.role == GymCoreRole.owner)
          OutlinedButton.icon(
            onPressed: _resetPassword,
            icon: const Icon(Icons.password_rounded),
            label: const Text('Cambiar contraseña del propietario'),
          ),
      ],
    );
  }

  Widget _editorView() {
    final groups = <String, List<AppPermission>>{};
    for (final permission in AppPermissions.all) {
      groups.putIfAbsent(permission.group, () => []);
      groups[permission.group]!.add(permission);
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _editing ? 'Cuenta del empleado' : 'Crear cuenta de empleado',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'El rol aplica una plantilla. Después puedes cambiar los permisos de esta persona.',
            style: TextStyle(color: AppTheme.mutedText(context)),
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _fullName,
            decoration: const InputDecoration(labelText: 'Nombre completo'),
            validator: (value) => (value ?? '').trim().length < 2
                ? 'Escribe el nombre.'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _username,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Nombre de usuario'),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.length < 3) return 'Usa al menos 3 caracteres.';
              if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(text)) {
                return 'Solo letras, números, punto, guion y guion bajo.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo (opcional)'),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) return null;
              return text.contains('@') && text.contains('.')
                  ? null
                  : 'Correo no válido.';
            },
          ),
          if (!_editing) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña temporal',
                helperText: 'Mínimo 8 caracteres.',
              ),
              validator: (value) => (value ?? '').length < 8
                  ? 'Usa al menos 8 caracteres.'
                  : null,
            ),
          ],
          const SizedBox(height: 22),
          const Text(
            'Rol base',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final role in GymCoreRole.all)
                ChoiceChip(
                  selected: _role == role,
                  label: Text(GymCoreRole.label(role)),
                  onSelected: (_) => _selectRole(role),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            GymCoreRole.description(_role),
            style: TextStyle(color: AppTheme.mutedText(context)),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'Permisos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(
                  () => _permissions = GymCoreRole.defaultPermissions(_role),
                ),
                child: const Text('Restablecer rol'),
              ),
            ],
          ),
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Text(
                entry.key,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final permission in entry.value)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _permissions.contains(permission.key),
                onChanged: (value) {
                  setState(() {
                    if (value) {
                      _permissions.add(permission.key);
                    } else {
                      _permissions.remove(permission.key);
                    }
                  });
                },
                title: Text(permission.label),
                subtitle: Text(permission.description),
              ),
          ],
          if (_editing) ...[
            const Divider(height: 30),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: const Text('Cuenta activa'),
              subtitle: const Text(
                'Al desactivarla, este empleado ya no podrá iniciar sesión.',
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _resetPassword,
                icon: const Icon(Icons.password_rounded),
                label: const Text('Cambiar contraseña'),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(
              _saving
                  ? 'Guardando...'
                  : _editing
                      ? 'Guardar cambios'
                      : 'Crear empleado',
            ),
          ),
        ],
      ),
    );
  }
}


class _PasswordResetDialog extends StatefulWidget {
  const _PasswordResetDialog();

  @override
  State<_PasswordResetDialog> createState() =>
      _PasswordResetDialogState();
}

class _PasswordResetDialogState
    extends State<_PasswordResetDialog> {
  final _controller = TextEditingController();

  bool _obscure = true;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _controller.text;

    if (password.length < 8) {
      setState(() {
        _errorText =
            'La contraseña debe tener al menos 8 caracteres.';
      });
      return;
    }

    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Cambiar contraseña',
      ),
      content: TextField(
        controller: _controller,
        obscureText: _obscure,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Nueva contraseña',
          helperText: 'Mínimo 8 caracteres.',
          errorText: _errorText,
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _obscure = !_obscure;
              });
            },
            icon: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'Cancelar',
          ),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(
            'Cambiar',
          ),
        ),
      ],
    );
  }
}
