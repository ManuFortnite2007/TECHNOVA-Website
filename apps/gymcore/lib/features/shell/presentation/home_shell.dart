import 'package:flutter/material.dart';

import '../../../core/auth/app_permissions.dart';
import '../../../core/auth/permission_service.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/models/local_user.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/gymcore_logo.dart';
import '../../common/presentation/feature_empty_page.dart';
import '../../members/presentation/members_page.dart';
import '../../memberships/presentation/memberships_page.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../../settings/presentation/settings_page.dart';

class HomeShell extends StatefulWidget {
  final LocalUser currentUser;
  final VoidCallback onLogout;
  final AppDatabase database;
  final ThemeController themeController;

  const HomeShell({
    super.key,
    required this.currentUser,
    required this.onLogout,
    required this.database,
    required this.themeController,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _loading = true;
  Set<String> _permissions = {};
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final service = PermissionService(database: widget.database);
    final permissions = await service.forUser(widget.currentUser);

    if (!mounted) return;
    setState(() {
      _permissions = permissions;
      _loading = false;
      _selectedIndex = 0;
    });
  }

  bool _has(AppPermission permission) =>
      _permissions.contains(permission.key);

  bool _hasAny(Iterable<AppPermission> permissions) =>
      permissions.any(_has);

  List<_Destination> get _destinations {
    final items = <_Destination>[];

    if (_has(AppPermissions.dashboardView)) {
      items.add(const _Destination(
        keyName: 'home',
        label: 'Inicio',
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
      ));
    }

    if (_has(AppPermissions.posUse)) {
      items.add(const _Destination(
        keyName: 'pos',
        label: 'Punto de venta',
        icon: Icons.point_of_sale_outlined,
        selectedIcon: Icons.point_of_sale_rounded,
      ));
    }

    if (_hasAny([
      AppPermissions.membersView,
      AppPermissions.membersManage,
    ])) {
      items.add(const _Destination(
        keyName: 'members',
        label: 'Socios',
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups_rounded,
      ));
    }

    if (_hasAny([
      AppPermissions.membershipsView,
      AppPermissions.membershipsManage,
    ])) {
      items.add(const _Destination(
        keyName: 'memberships',
        label: 'Membresías',
        icon: Icons.card_membership_outlined,
        selectedIcon: Icons.card_membership_rounded,
      ));
    }

    if (_hasAny([
      AppPermissions.inventoryView,
      AppPermissions.inventoryManage,
    ])) {
      items.add(const _Destination(
        keyName: 'inventory',
        label: 'Inventario',
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2_rounded,
      ));
    }

    if (_hasAny([
      AppPermissions.cashView,
      AppPermissions.cashManage,
    ])) {
      items.add(const _Destination(
        keyName: 'cash',
        label: 'Caja',
        icon: Icons.account_balance_wallet_outlined,
        selectedIcon: Icons.account_balance_wallet_rounded,
      ));
    }

    if (_has(AppPermissions.accessUse)) {
      items.add(const _Destination(
        keyName: 'access',
        label: 'Accesos',
        icon: Icons.qr_code_scanner_outlined,
        selectedIcon: Icons.qr_code_scanner_rounded,
      ));
    }

    if (_has(AppPermissions.reportsView)) {
      items.add(const _Destination(
        keyName: 'reports',
        label: 'Reportes',
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart_rounded,
      ));
    }

    if (_hasAny([
      AppPermissions.gymSettingsManage,
      AppPermissions.paymentSettingsManage,
      AppPermissions.usersManage,
    ])) {
      items.add(const _Destination(
        keyName: 'settings',
        label: 'Configuración',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
      ));
    }

    return items;
  }

  void _navigateLegacyIndex(int index) {
    const map = <int, String>{
      0: 'home',
      1: 'pos',
      2: 'members',
      3: 'memberships',
      4: 'inventory',
      5: 'cash',
      6: 'access',
      7: 'reports',
      8: 'settings',
    };

    final key = map[index];
    if (key == null) return;

    final destinations = _destinations;
    final target = destinations.indexWhere((item) => item.keyName == key);
    if (target >= 0) {
      setState(() => _selectedIndex = target);
    }
  }

  Widget _pageFor(_Destination destination) {
    switch (destination.keyName) {
      case 'home':
        return DashboardPage(onNavigate: _navigateLegacyIndex);
      case 'pos':
        return const FeatureEmptyPage(
          title: 'Punto de venta',
          subtitle: 'Ventas rápidas de productos y servicios.',
          icon: Icons.shopping_cart_checkout_rounded,
          emptyTitle: 'POS preparado',
          emptyText: 'Se conectará en el Sprint 3.',
          actionLabel: 'Nueva venta',
        );
      case 'members':
        return MembersPage(
          database: widget.database,
          currentUser: widget.currentUser,
          permissions: _permissions,
        );
      case 'memberships':
        return MembershipsPage(
          database: widget.database,
          permissions: _permissions,
        );
      case 'inventory':
        return const FeatureEmptyPage(
          title: 'Inventario',
          subtitle: 'Productos, existencias y precios.',
          icon: Icons.inventory_2_rounded,
          emptyTitle: 'Inventario vacío',
          emptyText: 'Se implementará con el POS.',
          actionLabel: 'Nuevo producto',
        );
      case 'cash':
        return const FeatureEmptyPage(
          title: 'Caja',
          subtitle: 'Ingresos, egresos, apertura y corte.',
          icon: Icons.account_balance_wallet_rounded,
          emptyTitle: 'Sin movimientos de caja',
          emptyText: 'La caja se conectará a ventas y membresías.',
          actionLabel: 'Abrir caja',
        );
      case 'access':
        return const FeatureEmptyPage(
          title: 'Accesos',
          subtitle: 'Control de entrada mediante QR.',
          icon: Icons.qr_code_scanner_rounded,
          emptyTitle: 'Escáner preparado',
          emptyText: 'La cámara y validación offline llegarán después.',
          actionLabel: 'Abrir escáner',
        );
      case 'reports':
        return const FeatureEmptyPage(
          title: 'Reportes',
          subtitle: 'Ventas, membresías, asistencia e inventario.',
          icon: Icons.bar_chart_rounded,
          emptyTitle: 'Sin datos todavía',
          emptyText: 'Los reportes se alimentarán de SQLite.',
        );
      case 'settings':
        return SettingsPage(
          database: widget.database,
          themeController: widget.themeController,
          currentUser: widget.currentUser,
          permissions: _permissions,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final destinations = _destinations;

    if (destinations.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, size: 48),
              const SizedBox(height: 12),
              const Text('Esta cuenta no tiene módulos habilitados.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: widget.onLogout,
                child: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      );
    }

    if (_selectedIndex >= destinations.length) {
      _selectedIndex = 0;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final tablet = constraints.maxWidth >= 820;
        final extended = constraints.maxWidth >= 1180;

        if (tablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  extended: extended,
                  minExtendedWidth: 238,
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  leading: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 18, 12, 24),
                    child: GymCoreLogo(size: 42, showText: extended),
                  ),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: IconButton(
                          tooltip: 'Cerrar sesión',
                          onPressed: widget.onLogout,
                          icon: const Icon(Icons.logout_rounded),
                        ),
                      ),
                    ),
                  ),
                  destinations: [
                    for (final item in destinations)
                      NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 64,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: BoxDecoration(
                          color: AppTheme.surface(context),
                          border: Border(
                            bottom: BorderSide(color: AppTheme.border(context)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 9,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Modo local',
                              style: TextStyle(color: AppTheme.mutedText(context)),
                            ),
                            const Spacer(),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  widget.currentUser.fullName,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  GymCoreRole.label(widget.currentUser.role),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.mutedText(context),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _pageFor(destinations[_selectedIndex]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const GymCoreLogo(size: 36)),
          drawer: Drawer(
            child: SafeArea(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: GymCoreLogo(),
                  ),
                  ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person_rounded),
                    ),
                    title: Text(widget.currentUser.fullName),
                    subtitle: Text(GymCoreRole.label(widget.currentUser.role)),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: destinations.length,
                      itemBuilder: (context, index) {
                        final item = destinations[index];
                        return ListTile(
                          selected: index == _selectedIndex,
                          leading: Icon(
                            index == _selectedIndex
                                ? item.selectedIcon
                                : item.icon,
                          ),
                          title: Text(item.label),
                          onTap: () {
                            Navigator.of(context).pop();
                            setState(() => _selectedIndex = index);
                          },
                        );
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Cerrar sesión'),
                    onTap: widget.onLogout,
                  ),
                ],
              ),
            ),
          ),
          body: _pageFor(destinations[_selectedIndex]),
        );
      },
    );
  }
}

class _Destination {
  final String keyName;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _Destination({
    required this.keyName,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
