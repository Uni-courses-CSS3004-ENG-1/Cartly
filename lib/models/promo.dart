/// A promo code the shopper can type at checkout.
class Promo {
  const Promo({
    required this.code,
    required this.label,
    this.percentOff = 0,
    this.freeDelivery = false,
  });

  final String code;
  final String label; // shown under the field, e.g. "10% off your items"
  final int percentOff;
  final bool freeDelivery;

  /// How much this code takes off an order.
  double discountFor({required double subtotal, required double deliveryFee}) {
    final items = subtotal * percentOff / 100;
    final delivery = freeDelivery ? deliveryFee : 0.0;
    // Rounded to cents, so the receipt adds up exactly.
    return ((items + delivery) * 100).round() / 100;
  }
}

/// Codes the demo store accepts.
const promoCodes = [
  Promo(code: 'NARXOZ10', label: '10% off your items', percentOff: 10),
  Promo(code: 'FREESHIP', label: 'Free Express delivery', freeDelivery: true),
];

/// The promo for [text] ("narxoz10 " works too), or null if there is none.
Promo? findPromo(String text) {
  final code = text.trim().toUpperCase();
  for (final promo in promoCodes) {
    if (promo.code == code) return promo;
  }
  return null;
}
