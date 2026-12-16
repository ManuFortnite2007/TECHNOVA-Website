class AppPermission {
  final String key;
  final String label;
  final String description;
  final String group;

  const AppPermission({
    required this.key,
    required this.label,
    required this.description,
    required this.group,
  });
}

class AppPermissions {
  static const dashboardView = AppPermission(
    key: 'dashboard.view',
    label: 'Inicio',
    description: 'Ver el panel principal del gimnasio.',
    group: 'General',
  );

  static const posUse = AppPermission(
    key: 'pos.use',
    label: 'Punto de venta',
    description: 'Realizar ventas y cobrar productos o servicios.',
    group: 'Operación',
  );

  static const membersView = AppPermission(
    key: 'members.view',
    label: 'Ver socios',
    description: 'Consultar la información de los socios.',
    group: 'Socios',
  );

  static const membersManage = AppPermission(
    key: 'members.manage',
    label: 'Administrar socios',
    description: 'Crear, editar y desactivar socios.',
    group: 'Socios',
  );

  static const membershipsView = AppPermission(
    key: 'memberships.view',
    label: 'Ver membresías',
    description: 'Consultar planes, estados y vencimientos.',
    group: 'Membresías',
  );

  static const membershipsManage = AppPermission(
    key: 'memberships.manage',
    label: 'Administrar membresías',
    description: 'Crear planes, renovar y modificar membresías.',
    group: 'Membresías',
  );

  static const inventoryView = AppPermission(
    key: 'inventory.view',
    label: 'Ver inventario',
    description: 'Consultar productos, precios y existencias.',
    group: 'Inventario',
  );

  static const inventoryManage = AppPermission(
    key: 'inventory.manage',
    label: 'Administrar inventario',
    description: 'Crear productos y modificar existencias o precios.',
    group: 'Inventario',
  );

  static const cashView = AppPermission(
    key: 'cash.view',
    label: 'Ver caja',
    description: 'Consultar movimientos y estado de caja.',
    group: 'Caja',
  );

  static const cashManage = AppPermission(
    key: 'cash.manage',
    label: 'Administrar caja',
    description: 'Abrir, cerrar y registrar movimientos de caja.',
    group: 'Caja',
  );

  static const accessUse = AppPermission(
    key: 'access.use',
    label: 'Control de accesos',
    description: 'Registrar y validar entradas al gimnasio.',
    group: 'Operación',
  );

  static const reportsView = AppPermission(
    key: 'reports.view',
    label: 'Reportes',
    description: 'Consultar reportes del gimnasio.',
    group: 'Administración',
  );

  static const gymSettingsManage = AppPermission(
    key: 'settings.gym',
    label: 'Configuración del gimnasio',
    description: 'Modificar nombre, logo, apariencia y reglas operativas.',
    group: 'Administración',
  );

  static const paymentSettingsManage = AppPermission(
    key: 'settings.payments',
    label: 'Métodos de pago',
    description: 'Activar o modificar métodos e integraciones de pago.',
    group: 'Administración',
  );

  static const usersManage = AppPermission(
    key: 'users.manage',
    label: 'Personal y permisos',
    description: 'Crear cuentas de empleados, asignar roles y editar permisos.',
    group: 'Administración',
  );

  static const all = <AppPermission>[
    dashboardView,
    posUse,
    membersView,
    membersManage,
    membershipsView,
    membershipsManage,
    inventoryView,
    inventoryManage,
    cashView,
    cashManage,
    accessUse,
    reportsView,
    gymSettingsManage,
    paymentSettingsManage,
    usersManage,
  ];

  static Set<String> get allKeys =>
      all.map((permission) => permission.key).toSet();
}

class GymCoreRole {
  static const owner = 'OWNER';
  static const admin = 'ADMIN';
  static const receptionist = 'RECEPTIONIST';
  static const seller = 'SELLER';

  static const all = <String>[
    admin,
    receptionist,
    seller,
  ];

  static String label(String role) {
    switch (role) {
      case owner:
        return 'Propietario';
      case admin:
        return 'Administrador';
      case receptionist:
        return 'Recepción';
      case seller:
        return 'Vendedor';
      default:
        return role;
    }
  }

  static String description(String role) {
    switch (role) {
      case owner:
        return 'Control total de GymCore. Este rol está protegido.';
      case admin:
        return 'Administración general y operación del gimnasio.';
      case receptionist:
        return 'Socios, membresías y control de accesos.';
      case seller:
        return 'Punto de venta, inventario y caja.';
      default:
        return '';
    }
  }

  static Set<String> defaultPermissions(String role) {
    switch (role) {
      case admin:
        return {
          AppPermissions.dashboardView.key,
          AppPermissions.posUse.key,
          AppPermissions.membersView.key,
          AppPermissions.membersManage.key,
          AppPermissions.membershipsView.key,
          AppPermissions.membershipsManage.key,
          AppPermissions.inventoryView.key,
          AppPermissions.inventoryManage.key,
          AppPermissions.cashView.key,
          AppPermissions.cashManage.key,
          AppPermissions.accessUse.key,
          AppPermissions.reportsView.key,
          AppPermissions.gymSettingsManage.key,
          AppPermissions.paymentSettingsManage.key,
          AppPermissions.usersManage.key,
        };
      case receptionist:
        return {
          AppPermissions.dashboardView.key,
          AppPermissions.membersView.key,
          AppPermissions.membersManage.key,
          AppPermissions.membershipsView.key,
          AppPermissions.membershipsManage.key,
          AppPermissions.accessUse.key,
        };
      case seller:
        return {
          AppPermissions.dashboardView.key,
          AppPermissions.posUse.key,
          AppPermissions.inventoryView.key,
          AppPermissions.cashView.key,
          AppPermissions.cashManage.key,
        };
      case owner:
        return AppPermissions.allKeys;
      default:
        return {AppPermissions.dashboardView.key};
    }
  }
}
