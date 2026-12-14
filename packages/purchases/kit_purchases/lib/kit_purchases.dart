/// In-app purchases behind one interface: [PurchasesService], its
/// [PurchaseResult] and [Product] types, and [NoopPurchasesService] for
/// platforms without a store.
library;

export 'src/noop_purchases_service.dart';
export 'src/product.dart';
export 'src/purchase_result.dart';
export 'src/purchases_service.dart';
