import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_state.dart';
import '../models/product.dart';
import '../models/sale.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final Map<String, SaleItem> _cart = {};

  void _addToCart(Product p) {
    setState(() {
      final existing = _cart[p.id];
      _cart[p.id] = SaleItem(
        productId: p.id,
        name: p.name,
        price: p.price,
        quantity: (existing?.quantity ?? 0) + 1,
      );
    });
  }

  void _removeFromCart(String productId) {
    setState(() => _cart.remove(productId));
  }

  double get _total => _cart.values.fold(0, (sum, i) => sum + i.subtotal);

  Future<void> _checkout(AppState appState) async {
    if (_cart.isEmpty) return;
    final sale = Sale(
      id: const Uuid().v4(),
      items: _cart.values.toList(),
      total: _total,
      cashierId: appState.user?.uid ?? '',
      cashierName: appState.user?.email ?? 'unknown',
      createdAt: DateTime.now(),
    );
    await appState.firestoreService!.recordSale(sale);
    setState(() => _cart.clear());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sale recorded')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final fs = appState.firestoreService!;

    return Row(
      children: [
        // Product grid
        Expanded(
          flex: 3,
          child: StreamBuilder<List<Product>>(
            stream: fs.watchProducts(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final products = snap.data!;
              if (products.isEmpty) return const Center(child: Text('No products yet'));
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: products.length,
                itemBuilder: (context, i) {
                  final p = products[i];
                  final outOfStock = p.stock <= 0;
                  return Card(
                    child: InkWell(
                      onTap: outOfStock ? null : () => _addToCart(p),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            const Spacer(),
                            Text('Rs. ${p.price.toStringAsFixed(2)}'),
                            Text(
                              outOfStock ? 'Out of stock' : 'Stock: ${p.stock}',
                              style: TextStyle(
                                  fontSize: 12, color: outOfStock ? Colors.red : Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const VerticalDivider(width: 1),
        // Cart
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: _cart.values
                      .map((item) => ListTile(
                            dense: true,
                            title: Text(item.name),
                            subtitle: Text('${item.quantity} × Rs. ${item.price.toStringAsFixed(2)}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _removeFromCart(item.productId),
                            ),
                          ))
                      .toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 18)),
                        Text('Rs. ${_total.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _cart.isEmpty ? null : () => _checkout(appState),
                        child: const Text('Checkout'),
                      ),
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
