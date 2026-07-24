import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/staff.dart';

/// Every read/write is scoped under businesses/{businessId}/... so tenant
/// isolation is enforced by path structure AND mirrored by your Firestore
/// Security Rules (server-side businessId resolution from custom claims).
class FirestoreService {
  final String businessId;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  FirestoreService(this.businessId);

  CollectionReference get _business =>
      _db.collection('businesses').doc(businessId).collection('_root');

  DocumentReference get _businessDoc => _db.collection('businesses').doc(businessId);

  // ---------- Products / Inventory ----------
  Stream<List<Product>> watchProducts() {
    return _businessDoc.collection('products').orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((d) => Product.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> upsertProduct(Product p) {
    return _businessDoc.collection('products').doc(p.id).set(p.toMap());
  }

  Future<void> adjustStock(String productId, int delta) {
    return _businessDoc.collection('products').doc(productId).update({
      'stock': FieldValue.increment(delta),
    });
  }

  // ---------- Sales ----------
  Future<void> recordSale(Sale sale) async {
    final batch = _db.batch();
    final saleRef = _businessDoc.collection('sales').doc(sale.id);
    batch.set(saleRef, sale.toMap());
    for (final item in sale.items) {
      final productRef = _businessDoc.collection('products').doc(item.productId);
      batch.update(productRef, {'stock': FieldValue.increment(-item.quantity)});
    }
    await batch.commit();
  }

  Stream<List<Sale>> watchRecentSales({int limit = 50}) {
    return _businessDoc
        .collection('sales')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Sale.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());
  }

  // ---------- Staff ----------
  Stream<List<StaffMember>> watchStaff() {
    return _businessDoc.collection('staff').snapshots().map(
          (snap) => snap.docs
              .map((d) => StaffMember.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> setStaffActive(String staffId, bool active) {
    return _businessDoc.collection('staff').doc(staffId).update({'active': active});
  }

  // ---------- Reports ----------
  Future<double> totalSalesBetween(DateTime start, DateTime end) async {
    final snap = await _businessDoc
        .collection('sales')
        .where('createdAt', isGreaterThanOrEqualTo: start.toIso8601String())
        .where('createdAt', isLessThanOrEqualTo: end.toIso8601String())
        .get();
    double total = 0;
    for (final d in snap.docs) {
      total += ((d.data())['total'] ?? 0).toDouble();
    }
    return total;
  }
}
