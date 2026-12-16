import 'package:flutter/material.dart';

import '../../../core/auth/app_permissions.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/date_utils.dart';
import '../../../core/database/models/member.dart';
import '../../../core/database/models/membership_plan.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_header.dart';

class MembershipsPage extends StatefulWidget {
  final AppDatabase database;
  final Set<String> permissions;

  const MembershipsPage({
    super.key,
    required this.database,
    required this.permissions,
  });

  @override
  State<MembershipsPage> createState() => _MembershipsPageState();
}

class _MembershipsPageState extends State<MembershipsPage> {
  bool _loading = true;
  List<MembershipPlan> _plans = [];
  List<MemberSummary> _expiring = [];
  Map<String, int> _metrics = const {};

  bool get _canManage => widget.permissions.contains(
        AppPermissions.membershipsManage.key,
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plans = await widget.database.getMembershipPlans();
    final expiring = await widget.database.getExpiringMemberSummaries(days: 7);
    final metrics = await widget.database.getMemberMetrics();
    if (!mounted) return;

    setState(() {
      _plans = plans;
      _expiring = expiring;
      _metrics = metrics;
      _loading = false;
    });
  }

  Future<void> _newPlan() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MembershipPlanEditorPage(database: widget.database),
      ),
    );
    if (changed == true) await _load();
  }

  Future<void> _editPlan(MembershipPlan plan) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MembershipPlanEditorPage(
          database: widget.database,
          plan: plan,
        ),
      ),
    );
    if (changed == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 90),
      children: [
        PageHeader(
          title: 'Membresías',
          subtitle: 'Administra los planes y consulta vencimientos próximos.',
          trailing: _canManage
              ? FilledButton.icon(
                  onPressed: _newPlan,
                  icon: const Icon(Icons.add_card_rounded),
                  label: const Text('Nuevo plan'),
                )
              : null,
        ),
        const SizedBox(height: 18),
        _MetricsRow(metrics: _metrics),
        const SizedBox(height: 22),
        Text(
          'Planes',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 10),
        if (_plans.isEmpty)
          _EmptyCard(
            icon: Icons.card_membership_outlined,
            title: 'No hay planes',
            text: 'Crea el primer plan de membresía para este gimnasio.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 650
                      ? 2
                      : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _plans.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: 176,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final plan = _plans[index];
                  return _PlanCard(
                    plan: plan,
                    editable: _canManage,
                    onTap: () => _editPlan(plan),
                  );
                },
              );
            },
          ),
        const SizedBox(height: 24),
        Text(
          'Vencen en los próximos 7 días',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 10),
        if (_expiring.isEmpty)
          const _EmptyCard(
            icon: Icons.event_available_outlined,
            title: 'Sin vencimientos próximos',
            text: 'No hay membresías que venzan durante los próximos 7 días.',
          )
        else
          ..._expiring.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person_rounded),
                ),
                title: Text(item.member.fullName),
                subtitle: Text(
                  '${item.planName ?? 'Membresía'} · ${item.member.memberNumber}',
                ),
                trailing: Text(
                  displayDate(item.membershipEndDate),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricsRow extends StatelessWidget {
  final Map<String, int> metrics;
  const _MetricsRow({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final cards = [
      ('Socios', metrics['total'] ?? 0, Icons.groups_rounded),
      ('Activas', metrics['active'] ?? 0, Icons.check_circle_outline_rounded),
      ('Tolerancia', metrics['grace'] ?? 0, Icons.schedule_rounded),
      ('Vencidas', metrics['expired'] ?? 0, Icons.warning_amber_rounded),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 110,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final item = cards[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border(context)),
              ),
              child: Row(
                children: [
                  CircleAvatar(child: Icon(item.$3)),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.$2}',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                      Text(item.$1, style: TextStyle(color: AppTheme.mutedText(context))),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PlanCard extends StatelessWidget {
  final MembershipPlan plan;
  final bool editable;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.editable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: editable ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                  ),
                  Chip(label: Text(plan.active ? 'Activo' : 'Inactivo')),
                ],
              ),
              const Spacer(),
              Text(
                moneyFromCents(plan.priceCents),
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _planDescription(plan),
                style: TextStyle(color: AppTheme.mutedText(context)),
              ),
              if (editable) ...[
                const SizedBox(height: 8),
                const Text('Toca para editar', style: TextStyle(fontSize: 11)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _EmptyCard({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(text, style: TextStyle(color: AppTheme.mutedText(context))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MembershipPlanEditorPage extends StatefulWidget {
  final AppDatabase database;
  final MembershipPlan? plan;

  const MembershipPlanEditorPage({
    super.key,
    required this.database,
    this.plan,
  });

  @override
  State<MembershipPlanEditorPage> createState() => _MembershipPlanEditorPageState();
}

class _MembershipPlanEditorPageState extends State<MembershipPlanEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _days = TextEditingController();
  String _type = 'DAYS';
  bool _active = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final plan = widget.plan;
    if (plan != null) {
      _name.text = plan.name;
      _price.text = (plan.priceCents / 100).toStringAsFixed(0);
      _days.text = '${plan.durationDays}';
      _type = plan.planType;
      _active = plan.active;
    } else {
      _days.text = '30';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _days.dispose();
    super.dispose();
  }

  int _priceCents() {
    final value = double.tryParse(_price.text.replaceAll(',', '.')) ?? 0;
    return (value * 100).round();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final duration = _type == 'DAY_PASS' ? 1 : int.tryParse(_days.text) ?? 1;
    final weekdays = _type == 'WEEKDAYS' ? '1,2,3,4,5' : null;

    try {
      if (widget.plan == null) {
        await widget.database.createMembershipPlan(
          name: _name.text,
          priceCents: _priceCents(),
          planType: _type,
          durationDays: duration,
          allowedWeekdays: weekdays,
        );
      } else {
        await widget.database.updateMembershipPlan(
          planId: widget.plan!.id,
          name: _name.text,
          priceCents: _priceCents(),
          planType: _type,
          durationDays: duration,
          allowedWeekdays: weekdays,
          active: _active,
        );
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar el plan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.plan != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar plan' : 'Nuevo plan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Nombre del plan'),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Escribe un nombre.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Precio', prefixText: r'$ '),
                    validator: (_) => _priceCents() <= 0 ? 'El precio debe ser mayor que cero.' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Tipo de vigencia'),
                    items: const [
                      DropdownMenuItem(value: 'DAYS', child: Text('Días corridos')),
                      DropdownMenuItem(value: 'WEEKDAYS', child: Text('Días hábiles · lunes a viernes')),
                      DropdownMenuItem(value: 'DAY_PASS', child: Text('Visita · un día')),
                    ],
                    onChanged: (value) => setState(() => _type = value ?? 'DAYS'),
                  ),
                  if (_type != 'DAY_PASS') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _days,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _type == 'WEEKDAYS'
                            ? 'Cantidad de días hábiles'
                            : 'Duración en días',
                      ),
                      validator: (value) {
                        final days = int.tryParse(value ?? '') ?? 0;
                        return days <= 0 ? 'La duración debe ser mayor que cero.' : null;
                      },
                    ),
                  ],
                  if (editing) ...[
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _active,
                      onChanged: (value) => setState(() => _active = value),
                      title: const Text('Plan activo'),
                      subtitle: const Text(
                        'Al desactivarlo no se podrá asignar a nuevas membresías, pero el historial permanece.',
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'Guardando...' : 'Guardar plan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _planDescription(MembershipPlan plan) {
  switch (plan.planType) {
    case 'DAY_PASS':
      return 'Visita de un día';
    case 'WEEKDAYS':
      return '${plan.durationDays} días hábiles · L-V';
    default:
      return '${plan.durationDays} días corridos';
  }
}
