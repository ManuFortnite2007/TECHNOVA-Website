class PaymentSettings {
  final bool cashEnabled;
  final bool transferEnabled;
  final bool manualCardEnabled;
  final bool mercadoPagoPointEnabled;
  final String mercadoPagoTerminalModel;
  final String mercadoPagoStatus;

  const PaymentSettings({
    required this.cashEnabled,
    required this.transferEnabled,
    required this.manualCardEnabled,
    required this.mercadoPagoPointEnabled,
    required this.mercadoPagoTerminalModel,
    required this.mercadoPagoStatus,
  });

  factory PaymentSettings.fromMap(Map<String, Object?> map) {
    return PaymentSettings(
      cashEnabled: (map['cash_enabled'] as int) == 1,
      transferEnabled: (map['transfer_enabled'] as int) == 1,
      manualCardEnabled: (map['manual_card_enabled'] as int) == 1,
      mercadoPagoPointEnabled:
          (map['mercado_pago_point_enabled'] as int) == 1,
      mercadoPagoTerminalModel:
          map['mercado_pago_terminal_model'] as String,
      mercadoPagoStatus: map['mercado_pago_status'] as String,
    );
  }
}
