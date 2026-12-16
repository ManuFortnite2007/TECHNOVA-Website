import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/logo_storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/gymcore_logo.dart';

class SetupWizardPage extends StatefulWidget {
  final AppDatabase database;
  final ThemeController themeController;
  final VoidCallback onFinished;

  const SetupWizardPage({
    super.key,
    required this.database,
    required this.themeController,
    required this.onFinished,
  });

  @override
  State<SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends State<SetupWizardPage> {
  final _logoStorage = LogoStorageService();
  final _gym = TextEditingController(text: 'Gym Monster');
  final _branch = TextEditingController(text: 'Principal');
  final _monthly = TextEditingController(text: '350');
  final _monthlyDays = TextEditingController(text: '30');
  final _weekly = TextEditingController(text: '120');
  final _visit = TextEditingController(text: '35');
  final _grace = TextEditingController(text: '3');
  final _notify = TextEditingController(text: '3');

  int _step = 0;
  bool _saving = false;
  bool _cash = true;
  bool _transfer = false;
  bool _manualCard = false;
  bool _mercadoPago = false;
  String _currency = 'MXN';
  String? _logoPath;

  int _cents(String text) =>
      ((double.tryParse(text.replaceAll(',', '.')) ?? 0) * 100).round();

  Future<void> _pickLogo() async {
    final path = await _logoStorage.pickAndStoreLogo();
    if (path != null && mounted) setState(() => _logoPath = path);
  }

  Future<void> _finish() async {
    if (_gym.text.trim().isEmpty || _branch.text.trim().isEmpty) {
      _message('Nombre y sucursal son obligatorios.');
      return;
    }
    if (_cents(_monthly.text) <= 0 ||
        _cents(_weekly.text) <= 0 ||
        _cents(_visit.text) <= 0) {
      _message('Los precios deben ser mayores que cero.');
      return;
    }
    if (!_cash && !_transfer && !_manualCard && !_mercadoPago) {
      _message('Activa al menos un método de pago.');
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.database.createInitialSetup(
        InitialGymSetup(
          gymName: _gym.text,
          branchName: _branch.text,
          currencyCode: _currency,
          logoPath: _logoPath,
          themeMode: widget.themeController.mode.name,
          themePreset: widget.themeController.preset.id,
          gracePeriodDays: int.tryParse(_grace.text) ?? 3,
          notificationsDaysBefore: int.tryParse(_notify.text) ?? 3,
          monthlyPriceCents: _cents(_monthly.text),
          monthlyDurationDays: int.tryParse(_monthlyDays.text) ?? 30,
          weeklyPriceCents: _cents(_weekly.text),
          visitPriceCents: _cents(_visit.text),
          cashEnabled: _cash,
          transferEnabled: _transfer,
          manualCardEnabled: _manualCard,
          mercadoPagoPointEnabled: _mercadoPago,
        ),
      );
      await widget.themeController.load();
      if (mounted) widget.onFinished();
    } catch (e) {
      _message('No se pudo guardar: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_general(), _appearance(), _memberships(), _payments()];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
              color: AppTheme.surface(context),
              child: Row(
                children: [
                  const GymCoreLogo(size: 42),
                  const Spacer(),
                  Text('Paso ${_step + 1} de 4'),
                ],
              ),
            ),
            LinearProgressIndicator(value: (_step + 1) / 4),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: pages[_step],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(18),
              color: AppTheme.surface(context),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(
                      onPressed: _saving ? null : () => setState(() => _step--),
                      child: const Text('Atrás'),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _saving
                        ? null
                        : () {
                            if (_step < 3) {
                              setState(() => _step++);
                            } else {
                              _finish();
                            }
                          },
                    icon: Icon(_step == 3
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded),
                    label: Text(_saving
                        ? 'Guardando...'
                        : _step == 3
                            ? 'Finalizar'
                            : 'Continuar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(String title, String subtitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: AppTheme.mutedText(context))),
          const SizedBox(height: 26),
        ],
      );

  Widget _general() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Configura tu gimnasio',
              'Estos datos aparecerán después en GymCore, reportes y tickets.'),
          Center(
            child: Column(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceSoft(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.border(context)),
                  ),
                  child: _logoPath == null
                      ? Icon(Icons.fitness_center_rounded,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary)
                      : Image.file(File(_logoPath!), fit: BoxFit.cover),
                ),
                TextButton.icon(
                  onPressed: _pickLogo,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(_logoPath == null ? 'Seleccionar logo' : 'Cambiar logo'),
                ),
              ],
            ),
          ),
          TextField(controller: _gym, decoration: const InputDecoration(labelText: 'Nombre del gimnasio')),
          const SizedBox(height: 12),
          TextField(controller: _branch, decoration: const InputDecoration(labelText: 'Sucursal')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Moneda'),
            items: const [
              DropdownMenuItem(value: 'MXN', child: Text('MXN · Peso mexicano')),
              DropdownMenuItem(value: 'USD', child: Text('USD · Dólar estadounidense')),
            ],
            onChanged: (v) => setState(() => _currency = v ?? 'MXN'),
          ),
        ],
      );

  Widget _appearance() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Apariencia', 'Elige el estilo inicial. Se puede cambiar después.'),
          SegmentedButton<GymCoreThemeMode>(
            segments: const [
              ButtonSegment(value: GymCoreThemeMode.light, label: Text('Claro'), icon: Icon(Icons.light_mode_rounded)),
              ButtonSegment(value: GymCoreThemeMode.dark, label: Text('Oscuro'), icon: Icon(Icons.dark_mode_rounded)),
              ButtonSegment(value: GymCoreThemeMode.system, label: Text('Sistema'), icon: Icon(Icons.phone_android_rounded)),
            ],
            selected: {widget.themeController.mode},
            onSelectionChanged: (v) => widget.themeController.setMode(v.first),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final preset in GymCoreThemePresets.all)
                ChoiceChip(
                  selected: preset.id == widget.themeController.preset.id,
                  avatar: CircleAvatar(backgroundColor: preset.seedColor),
                  label: Text(preset.name),
                  onSelected: (_) => widget.themeController.setPreset(preset),
                ),
            ],
          ),
        ],
      );

  Widget _memberships() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Membresías iniciales',
              'Gym Monster queda precargado, pero todo se podrá editar.'),
          _money('Mensual · precio', _monthly),
          const SizedBox(height: 12),
          TextField(controller: _monthlyDays, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Mensual · duración en días')),
          const SizedBox(height: 12),
          _money('Semanal L-V · precio', _weekly),
          const SizedBox(height: 12),
          _money('Visita · precio', _visit),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: TextField(controller: _grace, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tolerancia (días)'))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: _notify, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Avisar antes (días)'))),
            ],
          ),
        ],
      );

  Widget _money(String label, TextEditingController controller) => TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, prefixText: r'$ '),
      );

  Widget _payments() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Métodos de pago',
              'Activa solo lo que usará el gimnasio. Mercado Pago queda preparado, no conectado todavía.'),
          _switch('Efectivo', 'Cobro directo en caja.', Icons.payments_rounded, _cash, (v) => setState(() => _cash = v)),
          _switch('Transferencia', 'Registrar transferencias.', Icons.account_balance_rounded, _transfer, (v) => setState(() => _transfer = v)),
          _switch('Tarjeta manual', 'Registrar un pago procesado externamente.', Icons.credit_card_rounded, _manualCard, (v) => setState(() => _manualCard = v)),
          _switch('Mercado Pago Point', 'Point Smart 2 · integración futura mediante GymCore Cloud.', Icons.contactless_rounded, _mercadoPago, (v) => setState(() => _mercadoPago = v)),
          if (_mercadoPago)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Estado inicial: NO CONECTADO. GymCore ya guardará que este gimnasio quiere usar Point Smart 2, pero las credenciales privadas se configurarán después en la nube.',
              ),
            ),
        ],
      );

  Widget _switch(String title, String subtitle, IconData icon, bool value,
          ValueChanged<bool> onChanged) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border(context)),
        ),
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          secondary: Icon(icon),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(subtitle),
        ),
      );
}
