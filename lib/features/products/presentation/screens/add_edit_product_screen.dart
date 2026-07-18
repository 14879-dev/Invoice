import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../company/presentation/providers/company_provider.dart';
import '../providers/products_provider.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  const AddEditProductScreen({super.key, this.productId});
  final String? productId;

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameCtrl;
  late TextEditingController _skuCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _taxCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _descCtrl;

  bool _isLoading = false;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _skuCtrl = TextEditingController();
    _priceCtrl = TextEditingController();
    _taxCtrl = TextEditingController();
    _categoryCtrl = TextEditingController();
    _descCtrl = TextEditingController();
    
    if (widget.productId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadProduct());
    } else {
      _isInit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final company = ref.read(companyProvider).valueOrNull;
        if (company != null && company.defaultTaxRate > 0) {
          _taxCtrl.text = company.defaultTaxRate.toString();
        }
      });
    }
  }

  Future<void> _loadProduct() async {
    final product = await ref.read(productProvider(widget.productId!).future);
    if (product != null && mounted) {
      setState(() {
        _nameCtrl.text = product.name;
        _skuCtrl.text = product.sku;
        _priceCtrl.text = product.unitPrice.toString();
        _taxCtrl.text = product.taxRate.toString();
        _categoryCtrl.text = product.category;
        _descCtrl.text = product.description;
        _isInit = true;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _priceCtrl.dispose();
    _taxCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    
    try {
      final price = double.tryParse(_priceCtrl.text) ?? 0.0;
      final tax = double.tryParse(_taxCtrl.text) ?? 0.0;
      
      if (widget.productId == null) {
        await ref.read(productsProvider.notifier).addProduct(
          name: _nameCtrl.text.trim(),
          sku: _skuCtrl.text.trim(),
          unitPrice: price,
          taxRate: tax,
          category: _categoryCtrl.text.trim(),
          description: _descCtrl.text.trim(),
        );
      } else {
        final existing = await ref.read(productProvider(widget.productId!).future);
        if (existing != null) {
          final updated = existing.copyWith(
            name: _nameCtrl.text.trim(),
            sku: _skuCtrl.text.trim(),
            unitPrice: price,
            taxRate: tax,
            category: _categoryCtrl.text.trim(),
            description: _descCtrl.text.trim(),
          );
          await ref.read(productsProvider.notifier).updateProduct(updated);
        }
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.coral),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.productId != null;
    final symbol = ref.watch(appSettingsProvider).currencySymbol;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(title: isEdit ? 'Edit Product' : 'New Product'),
      body: AppGradientBackground(
        child: !_isInit
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      GlassContainer(
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Basic Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            _buildField(controller: _nameCtrl, label: 'Product/Service Name *', icon: Icons.inventory_2_outlined, validator: (v) => Validators.required(v, 'Name')),
                            const SizedBox(height: 16),
                            _buildField(controller: _skuCtrl, label: 'SKU / Item Code', icon: Icons.qr_code_2_outlined),
                            const SizedBox(height: 16),
                            _buildField(controller: _categoryCtrl, label: 'Category', icon: Icons.category_outlined),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassContainer(
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pricing & Tax', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: _buildField(
                                    controller: _priceCtrl, 
                                    label: 'Unit Price *', 
                                    icon: Icons.attach_money_outlined, 
                                    type: const TextInputType.numberWithOptions(decimal: true),
                                    validator: (v) => Validators.positiveNumber(v, 'Price'),
                                    prefixText: '$symbol ',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 1,
                                  child: _buildField(
                                    controller: _taxCtrl, 
                                    label: 'Tax %', 
                                    icon: Icons.percent_outlined, 
                                    type: const TextInputType.numberWithOptions(decimal: true),
                                    validator: Validators.percentage,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassContainer(
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            _buildField(controller: _descCtrl, label: 'Product Description', icon: Icons.description_outlined, maxLines: 3),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _save,
                          child: _isLoading
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Save Product'),
                        ),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType type = TextInputType.text,
    int maxLines = 1,
    String? prefixText,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        prefixText: prefixText,
      ),
      validator: validator,
    );
  }
}
