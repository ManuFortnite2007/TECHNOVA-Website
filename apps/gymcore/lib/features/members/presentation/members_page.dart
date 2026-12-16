import 'package:flutter/material.dart';

import '../../../core/auth/app_permissions.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/date_utils.dart';
import '../../../core/database/models/local_user.dart';
import '../../../core/database/models/member.dart';
import '../../../core/database/models/member_subscription.dart';
import '../../../core/database/models/membership_plan.dart';
import '../../../core/database/models/payment_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_header.dart';

class MembersPage extends StatefulWidget {
  final AppDatabase database;
  final LocalUser currentUser;
  final Set<String> permissions;

  const MembersPage({
    super.key,
    required this.database,
    required this.currentUser,
    required this.permissions,
  });

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  final _search = TextEditingController();
  bool _loading = true;
  String _filter = 'ALL';
  List<MemberSummary> _items = [];

  bool get _canManage => widget.permissions.contains(
        AppPermissions.membersManage.key,
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await widget.database.getMemberSummaries(
      search: _search.text,
    );

    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  List<MemberSummary> get _filtered {
    if (_filter == 'ALL') return _items;
    return _items
        .where((item) => item.membershipStatus == _filter)
        .toList(growable: false);
  }

  Future<void> _createMember() async {
    final member = await Navigator.of(context).push<Member>(
      MaterialPageRoute(
        builder: (_) => MemberEditorPage(
          database: widget.database,
        ),
      ),
    );

    if (member != null) {
      await _load();
      if (!mounted) return;
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MemberDetailPage(
            database: widget.database,
            currentUser: widget.currentUser,
            permissions: widget.permissions,
            memberId: member.id,
          ),
        ),
      );
      await _load();
    }
  }

  Future<void> _openMember(Member member) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MemberDetailPage(
          database: widget.database,
          currentUser: widget.currentUser,
          permissions: widget.permissions,
          memberId: member.id,
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 90),
      children: [
        PageHeader(
          title: 'Socios',
          subtitle: 'Registra miembros, consulta su estado y abre su historial.',
          trailing: _canManage
              ? FilledButton.icon(
                  onPressed: _createMember,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Nuevo socio'),
                )
              : null,
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            final search = TextField(
              controller: _search,
              onChanged: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, número, teléfono o correo',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          _load();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            );

            final filter = DropdownButtonFormField<String>(
              initialValue: _filter,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: const [
                DropdownMenuItem(value: 'ALL', child: Text('Todos')),
                DropdownMenuItem(value: 'ACTIVE', child: Text('Activos')),
                DropdownMenuItem(value: 'GRACE', child: Text('Tolerancia')),
                DropdownMenuItem(value: 'EXPIRED', child: Text('Vencidos')),
                DropdownMenuItem(value: 'NONE', child: Text('Sin membresía')),
                DropdownMenuItem(value: 'INACTIVE', child: Text('Inactivos')),
              ],
              onChanged: (value) {
                setState(() => _filter = value ?? 'ALL');
              },
            );

            if (wide) {
              return Row(
                children: [
                  Expanded(flex: 3, child: search),
                  const SizedBox(width: 12),
                  Expanded(child: filter),
                ],
              );
            }

            return Column(
              children: [
                search,
                const SizedBox(height: 12),
                filter,
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_filtered.isEmpty)
          _EmptyMembers(canManage: _canManage, onCreate: _createMember)
        else
          ..._filtered.map(
            (summary) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MemberCard(
                summary: summary,
                onTap: () => _openMember(summary.member),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyMembers extends StatelessWidget {
  final bool canManage;
  final VoidCallback onCreate;

  const _EmptyMembers({required this.canManage, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: AppTheme.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Column(
        children: [
          const Icon(Icons.groups_2_outlined, size: 52),
          const SizedBox(height: 12),
          const Text(
            'No hay socios para mostrar',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'Los socios que registres quedarán guardados localmente en la tablet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.mutedText(context)),
          ),
          if (canManage) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Registrar primer socio'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final MemberSummary summary;
  final VoidCallback onTap;

  const _MemberCard({required this.summary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = _statusText(summary.membershipStatus);
    final statusColor = _statusColor(context, summary.membershipStatus);

    return Material(
      color: AppTheme.surface(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border(context)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                child: Text(
                  _initials(summary.member.fullName),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.member.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${summary.member.memberNumber}${summary.member.phone == null ? '' : ' · ${summary.member.phone}'}',
                      style: TextStyle(color: AppTheme.mutedText(context)),
                    ),
                    if (summary.planName != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        '${summary.planName} · vence ${displayDate(summary.membershipEndDate)}',
                        style: TextStyle(color: AppTheme.mutedText(context)),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(28),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: statusColor.withAlpha(100)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

String _statusText(String status) {
  switch (status) {
    case 'ACTIVE':
      return 'Activa';
    case 'GRACE':
      return 'Tolerancia';
    case 'EXPIRED':
      return 'Vencida';
    case 'NONE':
      return 'Sin membresía';
    default:
      return 'Inactivo';
  }
}

Color _statusColor(BuildContext context, String status) {
  switch (status) {
    case 'ACTIVE':
      return Colors.green;
    case 'GRACE':
      return Colors.orange;
    case 'EXPIRED':
      return Theme.of(context).colorScheme.error;
    case 'NONE':
      return Colors.blueGrey;
    default:
      return Colors.grey;
  }
}

class MemberEditorPage extends StatefulWidget {
  final AppDatabase database;
  final Member? member;

  const MemberEditorPage({
    super.key,
    required this.database,
    this.member,
  });

  @override
  State<MemberEditorPage> createState() => _MemberEditorPageState();
}

class _MemberEditorPageState extends State<MemberEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _birthDate;
  bool _active = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    if (member != null) {
      _name.text = member.fullName;
      _phone.text = member.phone ?? '';
      _email.text = member.email ?? '';
      _notes.text = member.notes ?? '';
      _active = member.active;
      if (member.birthDate != null) {
        _birthDate = parseIsoDate(member.birthDate!);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (selected != null) setState(() => _birthDate = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      if (widget.member == null) {
        final member = await widget.database.createMember(
          fullName: _name.text,
          phone: _phone.text,
          email: _email.text,
          birthDate: _birthDate == null ? null : toIsoDate(_birthDate!),
          notes: _notes.text,
        );
        if (mounted) Navigator.of(context).pop(member);
      } else {
        await widget.database.updateMember(
          memberId: widget.member!.id,
          fullName: _name.text,
          phone: _phone.text,
          email: _email.text,
          birthDate: _birthDate == null ? null : toIsoDate(_birthDate!),
          notes: _notes.text,
          active: _active,
        );
        if (mounted) Navigator.of(context).pop(widget.member);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.member != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar socio' : 'Nuevo socio')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) => (value ?? '').trim().length < 2
                        ? 'Escribe el nombre del socio.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono (opcional)',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Correo (opcional)',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) return null;
                      return text.contains('@') && text.contains('.')
                          ? null
                          : 'Correo no válido.';
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickBirthDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha de nacimiento (opcional)',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                      child: Text(
                        _birthDate == null ? 'Sin especificar' : displayDate(toIsoDate(_birthDate!)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Notas (opcional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (editing) ...[
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _active,
                      onChanged: (value) => setState(() => _active = value),
                      title: const Text('Socio activo'),
                      subtitle: const Text(
                        'Un socio inactivo no podrá recibir nuevas membresías ni acceder al gimnasio.',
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
                    label: Text(_saving ? 'Guardando...' : 'Guardar socio'),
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

class MemberDetailPage extends StatefulWidget {
  final AppDatabase database;
  final LocalUser currentUser;
  final Set<String> permissions;
  final String memberId;

  const MemberDetailPage({
    super.key,
    required this.database,
    required this.currentUser,
    required this.permissions,
    required this.memberId,
  });

  @override
  State<MemberDetailPage> createState() => _MemberDetailPageState();
}

class _MemberDetailPageState extends State<MemberDetailPage> {
  Member? _member;
  MemberSummary? _summary;
  List<MemberSubscription> _subscriptions = [];
  bool _loading = true;

  bool get _canEdit => widget.permissions.contains(AppPermissions.membersManage.key);
  bool get _canMembership => widget.permissions.contains(AppPermissions.membershipsManage.key);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final member = await widget.database.getMemberById(widget.memberId);
    final summaries = await widget.database.getMemberSummaries();
    final subscriptions = await widget.database.getMemberSubscriptions(widget.memberId);
    if (!mounted) return;

    MemberSummary? summary;
    for (final item in summaries) {
      if (item.member.id == widget.memberId) {
        summary = item;
        break;
      }
    }

    setState(() {
      _member = member;
      _summary = summary;
      _subscriptions = subscriptions;
      _loading = false;
    });
  }

  Future<void> _edit() async {
    if (_member == null) return;
    await Navigator.of(context).push<Member>(
      MaterialPageRoute(
        builder: (_) => MemberEditorPage(
          database: widget.database,
          member: _member,
        ),
      ),
    );
    await _load();
  }

  Future<void> _renew() async {
    if (_member == null) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => MembershipRenewDialog(
        database: widget.database,
        currentUser: widget.currentUser,
        member: _member!,
      ),
    );
    if (saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_member == null) {
      return const Scaffold(body: Center(child: Text('El socio no existe.')));
    }

    final member = _member!;
    final summary = _summary;
    return Scaffold(
      appBar: AppBar(
        title: Text(member.fullName),
        actions: [
          if (_canEdit)
            IconButton(
              tooltip: 'Editar socio',
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              final profile = _ProfileCard(member: member);
              final membership = _MembershipCard(
                summary: summary,
                canRenew: _canMembership && member.active,
                onRenew: _renew,
              );
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: profile),
                    const SizedBox(width: 14),
                    Expanded(child: membership),
                  ],
                );
              }
              return Column(
                children: [
                  profile,
                  const SizedBox(height: 14),
                  membership,
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            'Historial de membresías',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          if (_subscriptions.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border(context)),
              ),
              child: const Text('Este socio todavía no tiene membresías registradas.'),
            )
          else
            ..._subscriptions.map(
              (subscription) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.card_membership_rounded),
                  ),
                  title: Text(subscription.planNameSnapshot),
                  subtitle: Text(
                    '${displayDate(subscription.startDate)} → ${displayDate(subscription.endDate)}\n${_paymentLabel(subscription.paymentMethod)} · ${moneyFromCents(subscription.pricePaidCents)}',
                  ),
                  isThreeLine: true,
                  trailing: subscription.status == 'CANCELLED'
                      ? const Chip(label: Text('Cancelada'))
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final Member member;
  const _ProfileCard({required this.member});

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                child: Text(
                  _initials(member.fullName),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.fullName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      member.memberNumber,
                      style: TextStyle(color: AppTheme.mutedText(context)),
                    ),
                  ],
                ),
              ),
              Chip(label: Text(member.active ? 'Activo' : 'Inactivo')),
            ],
          ),
          const SizedBox(height: 18),
          _InfoRow(icon: Icons.phone_outlined, label: member.phone ?? 'Sin teléfono'),
          _InfoRow(icon: Icons.mail_outline_rounded, label: member.email ?? 'Sin correo'),
          _InfoRow(
            icon: Icons.cake_outlined,
            label: member.birthDate == null ? 'Sin fecha de nacimiento' : displayDate(member.birthDate),
          ),
          if (member.notes != null) ...[
            const Divider(height: 26),
            Text(member.notes!, style: TextStyle(color: AppTheme.mutedText(context))),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.mutedText(context)),
          const SizedBox(width: 9),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  final MemberSummary? summary;
  final bool canRenew;
  final VoidCallback onRenew;

  const _MembershipCard({
    required this.summary,
    required this.canRenew,
    required this.onRenew,
  });

  @override
  Widget build(BuildContext context) {
    final status = summary?.membershipStatus ?? 'NONE';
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
          Row(
            children: [
              const Icon(Icons.card_membership_rounded),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Membresía',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
              Chip(label: Text(_statusText(status))),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            summary?.planName ?? 'Sin plan asignado',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            summary?.membershipEndDate == null
                ? 'Registra la primera membresía del socio.'
                : 'Vigencia acumulada hasta ${displayDate(summary!.membershipEndDate)}',
            style: TextStyle(color: AppTheme.mutedText(context)),
          ),
          if (canRenew) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRenew,
              icon: const Icon(Icons.autorenew_rounded),
              label: Text(summary?.membershipEndDate == null ? 'Asignar membresía' : 'Renovar'),
            ),
          ],
        ],
      ),
    );
  }
}

class MembershipRenewDialog extends StatefulWidget {
  final AppDatabase database;
  final LocalUser currentUser;
  final Member member;

  const MembershipRenewDialog({
    super.key,
    required this.database,
    required this.currentUser,
    required this.member,
  });

  @override
  State<MembershipRenewDialog> createState() => _MembershipRenewDialogState();
}

class _MembershipRenewDialogState extends State<MembershipRenewDialog> {
  bool _loading = true;
  bool _saving = false;
  List<MembershipPlan> _plans = [];
  PaymentSettings? _paymentSettings;
  MembershipPlan? _selectedPlan;
  String _paymentMethod = 'CASH';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plans = (await widget.database.getMembershipPlans())
        .where((plan) => plan.active)
        .toList(growable: false);
    final payments = await widget.database.getPaymentSettings();
    if (!mounted) return;

    String defaultMethod = 'CASH';
    if (payments != null && !payments.cashEnabled) {
      if (payments.transferEnabled) {
        defaultMethod = 'TRANSFER';
      } else if (payments.manualCardEnabled) {
        defaultMethod = 'MANUAL_CARD';
      } else if (payments.mercadoPagoPointEnabled) {
        defaultMethod = 'MERCADO_PAGO_POINT';
      }
    }

    setState(() {
      _plans = plans;
      _selectedPlan = plans.isEmpty ? null : plans.first;
      _paymentSettings = payments;
      _paymentMethod = defaultMethod;
      _loading = false;
    });
  }


  bool get _paymentReady {
    if (_paymentMethod != 'MERCADO_PAGO_POINT') return true;
    return _paymentSettings?.mercadoPagoStatus != 'NOT_CONFIGURED';
  }

  List<DropdownMenuItem<String>> _paymentItems() {
    final settings = _paymentSettings;
    if (settings == null) return const [];
    return [
      if (settings.cashEnabled)
        const DropdownMenuItem(value: 'CASH', child: Text('Efectivo')),
      if (settings.transferEnabled)
        const DropdownMenuItem(value: 'TRANSFER', child: Text('Transferencia')),
      if (settings.manualCardEnabled)
        const DropdownMenuItem(value: 'MANUAL_CARD', child: Text('Tarjeta manual')),
      if (settings.mercadoPagoPointEnabled)
        DropdownMenuItem(
          value: 'MERCADO_PAGO_POINT',
          enabled: settings.mercadoPagoStatus != 'NOT_CONFIGURED',
          child: Text(
            settings.mercadoPagoStatus == 'NOT_CONFIGURED'
                ? 'Mercado Pago Point · aún no conectado'
                : 'Mercado Pago Point',
          ),
        ),
    ];
  }

  Future<void> _save() async {
    final plan = _selectedPlan;
    if (plan == null) return;
    if (!_paymentReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mercado Pago Point todavía no está conectado.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.database.addSubscription(
        memberId: widget.member.id,
        planId: plan.id,
        paymentMethod: _paymentMethod,
        createdByUserId: widget.currentUser.id,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo registrar la membresía: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Membresía · ${widget.member.fullName}'),
      content: SizedBox(
        width: 520,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _plans.isEmpty
                ? const Text('No hay planes activos. Crea o activa un plan desde Membresías.')
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _selectedPlan?.id,
                        decoration: const InputDecoration(labelText: 'Plan'),
                        items: [
                          for (final plan in _plans)
                            DropdownMenuItem(
                              value: plan.id,
                              child: Text('${plan.name} · ${moneyFromCents(plan.priceCents)}'),
                            ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedPlan = _plans.firstWhere((plan) => plan.id == value);
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _paymentMethod,
                        decoration: const InputDecoration(labelText: 'Método de pago'),
                        items: _paymentItems(),
                        onChanged: (value) {
                          if (value != null) setState(() => _paymentMethod = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Si el socio todavía tiene días vigentes, la nueva membresía comenzará después de la fecha final actual para no perder tiempo pagado.',
                        ),
                      ),
                    ],
                  ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _loading || _plans.isEmpty || _saving || !_paymentReady ? null : _save,
          child: Text(_saving ? 'Guardando...' : 'Registrar'),
        ),
      ],
    );
  }
}

String _paymentLabel(String method) {
  switch (method) {
    case 'TRANSFER':
      return 'Transferencia';
    case 'MANUAL_CARD':
      return 'Tarjeta manual';
    case 'MERCADO_PAGO_POINT':
      return 'Mercado Pago Point';
    default:
      return 'Efectivo';
  }
}
