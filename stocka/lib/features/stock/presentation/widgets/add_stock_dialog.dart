import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/stock_item.dart';

/// Dialog form to add a new stock item with name, category, quantity,
/// location, expire date, and image upload.
class AddStockDialog extends StatefulWidget {
  const AddStockDialog({super.key});

  @override
  State<AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<AddStockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Pantry');
  final _quantityController = TextEditingController(text: '10');
  final _locationController = TextEditingController(text: 'Shelf A1');

  DateTime? _expireDate;
  String? _selectedImageLabel;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickExpireDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expireDate ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _expireDate = picked);
    }
  }

  void _pickImage() {
    setState(() {
      _selectedImageLabel =
          _selectedImageLabel == null ? 'item_photo.jpg' : null;
    });
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final now = DateTime.now();
      final item = StockItem(
        id: 'stk-${now.millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        sku: 'LOC-${_locationController.text.trim().toUpperCase()}',
        category: _categoryController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
        minThreshold: 5,
        unitPrice: 0,
        unit: 'units',
        updatedAt: now,
      );
      Navigator.of(context).pop(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expireText = _expireDate == null
        ? 'Select expire date'
        : '${_expireDate!.year}-${_expireDate!.month.toString().padLeft(2, '0')}-${_expireDate!.day.toString().padLeft(2, '0')}';

    return AlertDialog(
      title: const Text('Add Inventory Item'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image upload card
              InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.creamSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.creamBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add_a_photo_outlined,
                          color: AppTheme.espressoBrown),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedImageLabel ?? 'Upload item image',
                          style: const TextStyle(
                            color: AppTheme.espressoBrown,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_selectedImageLabel != null)
                        const Icon(Icons.check_circle,
                            color: AppTheme.warmCaramel, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter item name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter category' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: Icon(Icons.numbers_rounded),
                      ),
                      validator: (v) {
                        final parsed = int.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (v) =>
                          (v?.trim().isEmpty ?? true) ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickExpireDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(expireText),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add Item'),
        ),
      ],
    );
  }
}
