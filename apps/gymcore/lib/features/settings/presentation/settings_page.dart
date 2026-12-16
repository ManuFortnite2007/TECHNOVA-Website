import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/auth/app_permissions.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/models/gym_profile.dart';
import '../../../core/database/models/local_user.dart';
import '../../../core/database/models/payment_settings.dart';
import '../../../core/services/logo_storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/page_header.dart';
import 'user_management_page.dart';

class SettingsPage extends StatefulWidget {
  final AppDatabase database;
  final ThemeController themeController;
  final LocalUser currentUser;
  final Set<String> permissions;

  const SettingsPage({
    super.key,
    required this.database,
    required this.themeController,
    required this.currentUser,
    required this.permissions,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _logoStorage = LogoStorageService();
  final _name = TextEditingController();
  final _branch = TextEditingController();
  final _grace = TextEditingController();
  final _notify = TextEditingController();

  GymProfile? _profile;
  PaymentSettings? _payments;
  bool _loading = true;
  String _currency = 'MXN';
  String? _logoPath;
  bool _cash = true;
  bool _transfer = false;
  bool _manualCard = false;
  bool _mercadoPago = false;

  bool get _canGym => widget.permissions.contains(
        AppPermissions.gymSettingsManage.key,
      );

  bool get _canPayments => widget.permissions.contains(
        AppPermissions.paymentSettingsManage.key,
      );

  bool get _canUsers => widget.permissions.contains(
        AppPermissions.usersManage.key,
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _branch.dispose();
    _grace.dispose();
    _notify.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final profile = await widget.database.getGymProfile();
    final payments = await widget.database.getPaymentSettings();
    if (!mounted) return;

    _profile = profile;
    _payments = payments;

    if (profile != null) {
      _name.text = profile.name;
      _branch.text = profile.branchName;
      _currency = profile.currencyCode;
      _logoPath = profile.logoPath;
      _grace.text = '${profile.gracePeriodDays}';
      _notify.text = '${profile.notificationsDaysBefore}';
    }

    if (payments != null) {
      _cash = payments.cashEnabled;
      _transfer = payments.transferEnabled;
      _manualCard = payments.manualCardEnabled;
      _mercadoPago = payments.mercadoPagoPointEnabled;
    }

    setState(() => _loading = false);
  }

  Future<void> _pickLogo() async {
    final path = await _logoStorage.pickAndStoreLogo();
    if (path != null && mounted) {
      setState(() => _logoPath = path);
    }
  }

  Future<void> _saveGeneral() async {
    await widget.database.updateGeneral(
      name: _name.text,
      branchName: _branch.text,
      currencyCode: _currency,
      logoPath: _logoPath,
    );
    _snack('Configuración general guardada.');
  }

  Future<void> _saveOperational() async {
    await widget.database.updateOperationalSettings(
      gracePeriodDays: int.tryParse(_grace.text) ?? 0,
      notificationsDaysBefore: int.tryParse(_notify.text) ?? 0,
    );
    _snack('Reglas operativas guardadas.');
  }

  Future<void> _savePayments() async {
    if (!_cash && !_transfer && !_manualCard && !_mercadoPago) {
      _snack('Debe existir al menos un método de pago.');
      return;
    }

    await widget.database.updatePaymentSettings(
      cashEnabled: _cash,
      transferEnabled: _transfer,
      manualCardEnabled: _manualCard,
      mercadoPagoPointEnabled: _mercadoPago,
    );
    _snack('Métodos de pago guardados.');
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Widget _section(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_profile == null || _payments == null) {
      return const Center(child: Text('No se encontró la configuración.'));
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const PageHeader(
          title: 'Configuración',
          subtitle: 'Personaliza el gimnasio, los pagos y las cuentas de trabajo.',
        ),
        if (_canUsers) ...[
          const SizedBox(height: 18),
          _section(
            'Personal y permisos',
            Row(
              children: [
                const CircleAvatar(
                  child: Icon(Icons.manage_accounts_rounded),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Crea empleados, elige un rol base y decide exactamente qué módulos puede usar cada cuenta.',
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => UserManagementPage(
                          database: widget.database,
                          currentUser: widget.currentUser,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Administrar'),
                ),
              ],
            ),
          ),
        ],
        if (_canGym) ...[
          const SizedBox(height: 14),
          _section(
            'General',
            Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceSoft(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border(context)),
                      ),
                      child: _logoPath == null
                          ? Icon(
                              Icons.fitness_center_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : Image.file(File(_logoPath!), fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    TextButton.icon(
                      onPressed: _pickLogo,
                      icon: const Icon(Icons.image_outlined),
                      label: const Text('Cambiar logo'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del gimnasio',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _branch,
                  decoration: const InputDecoration(labelText: 'Sucursal'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _currency,
                  decoration: const InputDecoration(labelText: 'Moneda'),
                  items: const [
                    DropdownMenuItem(
                      value: 'MXN',
                      child: Text('MXN · Peso mexicano'),
                    ),
                    DropdownMenuItem(
                      value: 'USD',
                      child: Text('USD · Dólar estadounidense'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _currency = value ?? 'MXN');
                  },
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _saveGeneral,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section(
            'Apariencia',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<GymCoreThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: GymCoreThemeMode.light,
                      label: Text('Claro'),
                    ),
                    ButtonSegment(
                      value: GymCoreThemeMode.dark,
                      label: Text('Oscuro'),
                    ),
                    ButtonSegment(
                      value: GymCoreThemeMode.system,
                      label: Text('Sistema'),
                    ),
                  ],
                  selected: {widget.themeController.mode},
                  onSelectionChanged: (values) {
                    widget.themeController.setMode(values.first);
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final preset in GymCoreThemePresets.all)
                      ChoiceChip(
                        selected:
                            preset.id == widget.themeController.preset.id,
                        avatar: CircleAvatar(backgroundColor: preset.seedColor),
                        label: Text(preset.name),
                        onSelected: (_) {
                          widget.themeController.setPreset(preset);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section(
            'Operación',
            Column(
              children: [
                TextField(
                  controller: _grace,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Días de tolerancia',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notify,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Avisar antes de vencer (días)',
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _saveOperational,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_canPayments) ...[
          const SizedBox(height: 14),
          _section(
            'Métodos de pago',
            Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _cash,
                  onChanged: (value) => setState(() => _cash = value),
                  title: const Text('Efectivo'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _transfer,
                  onChanged: (value) => setState(() => _transfer = value),
                  title: const Text('Transferencia'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _manualCard,
                  onChanged: (value) => setState(() => _manualCard = value),
                  title: const Text('Tarjeta manual'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _mercadoPago,
                  onChanged: (value) => setState(() => _mercadoPago = value),
                  title: const Text('Mercado Pago Point'),
                  subtitle: const Text('Point Smart 2 · No conectado'),
                ),
                if (_mercadoPago)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'La estructura queda preparada para Point Smart 2. La conexión real se hará mediante GymCore Cloud.',
                    ),
                  ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _savePayments,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (!_canGym && !_canPayments && !_canUsers) ...[
          const SizedBox(height: 24),
          const Center(
            child: Text('Tu cuenta no tiene permisos de configuración.'),
          ),
        ],
      ],
    );
  }
}
