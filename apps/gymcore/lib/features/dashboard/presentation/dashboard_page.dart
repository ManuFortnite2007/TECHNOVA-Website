import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/metric_card.dart';
import '../../../core/widgets/page_header.dart';

class DashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardPage({
    super.key,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const PageHeader(
          title: 'Dashboard',
          subtitle: 'Resumen general de la operación del gimnasio.',
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1100
                ? 4
                : constraints.maxWidth >= 620
                    ? 2
                    : 1;

            final cards = const [
              MetricCard(
                label: 'Socios activos',
                value: '0',
                helper: 'Sin datos todavía',
                icon: Icons.groups_rounded,
              ),
              MetricCard(
                label: 'Ventas de hoy',
                value: r'$0.00',
                helper: 'POS local',
                icon: Icons.point_of_sale_rounded,
              ),
              MetricCard(
                label: 'Por vencer',
                value: '0',
                helper: 'Próximos 7 días',
                icon: Icons.warning_amber_rounded,
              ),
              MetricCard(
                label: 'Stock bajo',
                value: '0',
                helper: 'Productos por reponer',
                icon: Icons.inventory_2_outlined,
              ),
            ];

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent: 124,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (_, index) => cards[index],
            );
          },
        ),
        const SizedBox(height: 28),
        Text(
          'Acciones rápidas',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final actions = [
              _QuickAction(
                icon: Icons.shopping_cart_checkout_rounded,
                title: 'Nueva venta',
                subtitle: 'Abrir punto de venta',
                onTap: () => onNavigate(1),
              ),
              _QuickAction(
                icon: Icons.person_add_alt_1_rounded,
                title: 'Nuevo socio',
                subtitle: 'Registrar miembro',
                onTap: () => onNavigate(2),
              ),
              _QuickAction(
                icon: Icons.autorenew_rounded,
                title: 'Renovar',
                subtitle: 'Membresía de socio',
                onTap: () => onNavigate(3),
              ),
              _QuickAction(
                icon: Icons.qr_code_scanner_rounded,
                title: 'Acceso',
                subtitle: 'Abrir escáner',
                onTap: () => onNavigate(6),
              ),
            ];

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: actions.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: constraints.maxWidth >= 900 ? 4 : 2,
                mainAxisExtent: 110,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, index) => actions[index],
            );
          },
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.surface(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border(context)),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 24,
                child: Icon(Icons.cloud_off_rounded),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modo local preparado',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'GymCore funcionará con SQLite en la tablet y sincronizará con la nube cuando haya conexión.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border(context)),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.mutedText(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
