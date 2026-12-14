/// A product as the store shows it.
class Product {
  /// Creates a product.
  const Product({
    required this.id,
    required this.title,
    this.description = '',
    this.price = '',
  });

  /// The store's product id.
  final String id;

  /// The localized title.
  final String title;

  /// The localized description; empty when the store gives none.
  final String description;

  /// The price ready to show, e.g. "4,99 €". The exact format is the
  /// provider's; empty when the store gives none.
  final String price;
}
