import 'package:camel_receipts_app/features/receipts/presentation/providers/save_receipt_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/price_record.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/receipt.dart';

class ManualEntryPage extends ConsumerStatefulWidget {
  const ManualEntryPage({super.key});

  @override
  ConsumerState<ManualEntryPage> createState() => _ManualEntryPageState();
}

class _ManualEntryPageState extends ConsumerState<ManualEntryPage> {

  final _formKey = GlobalKey<FormState>();
  String _productName = '';
  double _price = 0.0;
  String _storeName = '';

  Future<void> _saveSimulatedReceipt() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final uuid = const Uuid();
    final receiptId = uuid.v4();
    final productId = _productName.toLowerCase().contains('arroz') 
        ? 'id-arroz-roa-123' 
        : uuid.v4();

    // CREAMOS EL PRODUCTO
    final newProduct = Product(
      id: productId,
      normalizedName: _productName,
    );

    final newReceipt = Receipt(
      id: receiptId, 
      storeName: _storeName, 
      date: DateTime.now(), 
      totalAmount: _price
    );

    final newRecord = PriceRecord(
      id: receiptId, 
      productId: productId, 
      receiptId: receiptId, 
      price: _price,
      date: DateTime.now()
    );

    await ref.read(saveReceiptProvider.notifier).actionSaveReceipt(
      newReceipt, 
      [newProduct], // <- Pasamos el producto aquí
      [newRecord]
    );

    if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt saved successfully!')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    final saveState = ref.watch(saveReceiptProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ingreso Manual')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Supermercado'),
                onSaved: (val) => _storeName = val ?? '',
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Producto (ej. Arroz Roa)'),
                onSaved: (val) => _productName = val ?? '',
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
                onSaved: (val) => _price = double.tryParse(val ?? '0') ?? 0.0,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                // Si está cargando, deshabilitamos el botón (null)
                onPressed: saveState.isLoading ? null : _saveSimulatedReceipt,
                child: saveState.isLoading
                    ? const SizedBox(
                        height: 20, 
                        width: 20, 
                        child: CircularProgressIndicator(strokeWidth: 2)
                      )
                    : const Text('Guardar y Simular Transacción'),
              ),
              // En tu manual_entry_page.dart
              ElevatedButton(
                onPressed: () {
                  // Usamos el ID hardcodeado de prueba para ver la gráfica
                  context.push('/dashboard/id-arroz-roa-123');
                },
                child: const Text('Ver Gráfica de Arroz Roa'),
              ),
              
            ],
          ),
        ),
      ),
    );
  }
}