import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_state.dart';
import '../models/product.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  void _showProductForm(BuildContext context, {Product? existing}) {
    final appState = context.read<AppState>();
    final nameCtrl = TextEditingController(text: existing?.name);
    final priceCtrl = TextEditingController(text: existing?.price.toString());
    final stockCtrl = TextEditingController(text: existing?.stock.toString());
    final categoryCtrl = TextEditingController(text: existing?.category ?? 'general');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(existing == null ? 'Add Product' : 'Edit Product',
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number),
            TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number),
            TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final product = Product(
                    id: existing?.id ?? const Uuid().v4(),
                    name: nameCtrl.text.trim(),
                    price: double.tryParse(priceCtrl.text) ?? 0,
                    stock: int.tryParse(stockCtrl.text) ?? 0,
                    category: categoryCtrl.text.trim(),
                  );
                  await appState.firestoreService!.upsertProduct(product);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final fs = appState.firestoreService!;

    return Scaffold(
      floatingActionButton: appState.isOwnerOrManager
          ? FloatingActionButton(
              onPressed: () => _showProductForm(context),
              child: const Icon(Icons.add),
            )
          : null,
      body: StreamBuilder<List<Product>>(
        stream: fs.watchProducts(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final products = snap.data!;
          if (products.isEmpty) return const Center(child: Text('No products yet'));
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return ListTile(
                title: Text(p.name),
                subtitle: Text('${p.category} · Stock: ${p.stock}'),
                trailing: Text('Rs. ${p.price.toStringAsFixed(2)}'),
                onTap: appState.isOwnerOrManager
                    ? () => _showProductForm(context, existing: p)
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
