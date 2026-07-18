import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../company/presentation/providers/company_provider.dart';
import '../../../customers/presentation/providers/customers_provider.dart';
import '../../../products/presentation/providers/products_provider.dart';
import '../../data/models/invoice_item_model.dart';
import '../../data/models/invoice_model.dart';
import '../providers/invoices_provider.dart';

class CreateInvoiceScreen extends ConsumerStatefulWidget {
  const CreateInvoiceScreen({super.key, this.invoiceId});
  final String? invoiceId;

  @override
  ConsumerState<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends ConsumerState<CreateInvoiceScreen> {
  bool _isLoading = false;
  bool _isInit = false;

  // Invoice Data
  String? _customerId;
  late TextEditingController _invNumCtrl;
  late TextEditingController _issueDateCtrl;
  late TextEditingController _dueDateCtrl;
  late TextEditingController _notesCtrl;
  late TextEditingController _termsCtrl;
  
  List<InvoiceItemModel> _items = [];
  double _discount = 0.0;
  String _existingStatus = 'draft';
  
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _invNumCtrl = TextEditingController();
    _issueDateCtrl = TextEditingController();
    _dueDateCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    _termsCtrl = TextEditingController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) => _initData());
  }
  
  @override
  void dispose() {
    _invNumCtrl.dispose();
    _issueDateCtrl.dispose();
    _dueDateCtrl.dispose();
    _notesCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final today = DateTime.now();
    final fmt = DateFormat('yyyy-MM-dd');

    if (widget.invoiceId != null) {
      final invoice = await ref.read(invoiceProvider(widget.invoiceId!).future);
      if (invoice != null && mounted) {
        setState(() {
          _customerId = invoice.customerId;
          _invNumCtrl.text = invoice.invoiceNumber;
          _issueDateCtrl.text = invoice.issueDate.split('T').first;
          _dueDateCtrl.text = invoice.dueDate.split('T').first;
          _notesCtrl.text = invoice.notes;
          _termsCtrl.text = invoice.terms;
          _items = List.from(invoice.items);
          _discount = invoice.discount;
          _existingStatus = invoice.status;
          _isInit = true;
        });
      }
    } else {
      // New Invoice defaults
      final company = ref.read(companyProvider).valueOrNull;
      
      setState(() {
        if (company != null) {
          _invNumCtrl.text = company.formattedNextNumber;
          _termsCtrl.text = company.termsConditions;
        } else {
          _invNumCtrl.text = 'INV-0001';
        }
        
        _issueDateCtrl.text = fmt.format(today);
        _dueDateCtrl.text = fmt.format(today.add(const Duration(days: 14)));
        _isInit = true;
      });
    }
  }

  // --- Calculations ---

  double get _subtotal => _items.fold(0, (sum, item) => sum + (item.quantity * item.unitPrice));
  double get _taxTotal => _items.fold(0, (sum, item) => sum + ((item.quantity * item.unitPrice) * (item.taxRate / 100)));
  double get _grandTotal => _subtotal + _taxTotal - _discount;

  // --- Pickers ---

  Future<void> _pickDate(TextEditingController ctrl) async {
    final current = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            onPrimary: Colors.white,
            surface: AppColors.navyCard,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        ctrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _addItem(dynamic product) {
    if (product == null) return;
    
    setState(() {
      _items.add(InvoiceItemModel(
        id: _uuid.v4(),
        invoiceId: '', // placeholder until saved
        productId: product.id,
        name: product.name,
        description: product.description,
        quantity: 1,
        unitPrice: product.unitPrice,
        taxRate: product.taxRate,
        total: product.unitPrice * 1 * (1 + product.taxRate / 100),
      ));
    });
  }

  // --- Save ---

  Future<void> _saveInvoice() async {
    if (_customerId == null) {
      _showSnack('Please select a customer', true);
      return;
    }
    if (_items.isEmpty) {
      _showSnack('Please add at least one item', true);
      return;
    }
    if (_invNumCtrl.text.trim().isEmpty) {
      _showSnack('Invoice number is required', true);
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final user = ref.read(authStateProvider).valueOrNull;
      if (user == null) throw Exception('No user found');
      
      final company = ref.read(companyProvider).valueOrNull;

      final invoice = InvoiceModel(
        id: widget.invoiceId ?? '',
        userId: user.id,
        customerId: _customerId!,
        invoiceNumber: _invNumCtrl.text.trim(),
        issueDate: '${_issueDateCtrl.text}T00:00:00.000Z',
        dueDate: '${_dueDateCtrl.text}T00:00:00.000Z',
        status: widget.invoiceId == null ? 'draft' : _existingStatus, // keep existing status if editing
        subtotal: _subtotal,
        taxTotal: _taxTotal,
        discount: _discount,
        grandTotal: _grandTotal,
        notes: _notesCtrl.text.trim(),
        terms: _termsCtrl.text.trim(),
        currency: ref.read(appSettingsProvider).currency,
        currencySymbol: ref.read(appSettingsProvider).currencySymbol,
        createdAt: '', // set in repo
        updatedAt: '',
        items: _items,
      );

      final saved = await ref.read(invoicesProvider.notifier).saveInvoice(invoice, isNew: widget.invoiceId == null);
      
      if (mounted) {
        _showSnack('Invoice saved!', false);
        context.pushReplacement('/invoices/${saved.id}');
      }
    } catch (e) {
      _showSnack('Error saving invoice: $e', true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, bool isError) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: isError ? AppColors.coral : AppColors.mintGreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final customers = ref.watch(customersProvider).valueOrNull ?? [];
    final products = ref.watch(productsProvider).valueOrNull ?? [];
    final company = ref.watch(companyProvider).valueOrNull;
    final symbol = ref.watch(appSettingsProvider).currencySymbol;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: widget.invoiceId == null ? 'New Invoice' : 'Edit Invoice',
      ),
      body: AppGradientBackground(
        child: !_isInit
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header details
                    GlassContainer(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildField(controller: _invNumCtrl, label: 'Invoice #'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _pickDate(_issueDateCtrl),
                                  child: AbsorbPointer(child: _buildField(controller: _issueDateCtrl, label: 'Issue Date', icon: Icons.calendar_today_outlined)),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _pickDate(_dueDateCtrl),
                                  child: AbsorbPointer(child: _buildField(controller: _dueDateCtrl, label: 'Due Date', icon: Icons.event_outlined)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Customer selection
                    GlassContainer(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Customer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _customerId,
                            decoration: InputDecoration(
                              labelText: 'Select Customer',
                              prefixIcon: const Icon(Icons.person_outline),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: customers.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                            onChanged: (val) => setState(() => _customerId = val),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Items List
                    GlassContainer(
                      isDark: isDark,
                      padding: const EdgeInsets.all(0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                TextButton.icon(
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Item'),
                                  onPressed: () => _showProductPicker(products),
                                ),
                              ],
                            ),
                          ),
                          if (_items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text('No items added yet.', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _items.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final item = _items[i];
                                return ListTile(
                                  title: Text(item.name),
                                  subtitle: Text('${item.quantity} x ${CurrencyFormatter.format(item.unitPrice, symbol: symbol)}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(CurrencyFormatter.format(item.quantity * item.unitPrice, symbol: symbol), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: AppColors.coral, size: 20),
                                        onPressed: () => setState(() => _items.removeAt(i)),
                                      ),
                                    ],
                                  ),
                                  onTap: () => _editItemDialog(i, symbol),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Totals
                    GlassContainer(
                      isDark: isDark,
                      child: Column(
                        children: [
                          _buildSummaryRow('Subtotal', _subtotal, symbol),
                          const SizedBox(height: 8),
                          _buildSummaryRow('Tax', _taxTotal, symbol),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Discount', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                              SizedBox(
                                width: 100,
                                height: 36,
                                child: TextFormField(
                                  initialValue: _discount.toString(),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  textAlign: TextAlign.right,
                                  decoration: InputDecoration(
                                    prefixText: symbol,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                    border: const OutlineInputBorder(),
                                  ),
                                  onChanged: (val) {
                                    setState(() => _discount = double.tryParse(val) ?? 0.0);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          _buildSummaryRow('Grand Total', _grandTotal, symbol, isTotal: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Notes & Terms
                    GlassContainer(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildField(controller: _notesCtrl, label: 'Notes to Customer', maxLines: 2),
                          const SizedBox(height: 16),
                          _buildField(controller: _termsCtrl, label: 'Terms & Conditions', maxLines: 2),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveInvoice,
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text(widget.invoiceId == null ? 'Save Draft & View' : 'Update Invoice'),
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
      ),
    );
  }

  void _showProductPicker(List<dynamic> products) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? AppColors.navyCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Select Product', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(p.name),
                      subtitle: Text(CurrencyFormatter.format(p.unitPrice, symbol: '\$')), // will use company symbol in UI
                      onTap: () {
                        _addItem(p);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _editItemDialog(int index, String symbol) {
    final item = _items[index];
    final qtyCtrl = TextEditingController(text: item.quantity.toString());
    final priceCtrl = TextEditingController(text: item.unitPrice.toString());
    final taxCtrl = TextEditingController(text: item.taxRate.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: priceCtrl, decoration: InputDecoration(labelText: 'Unit Price', prefixText: symbol), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 8),
            TextField(controller: taxCtrl, decoration: const InputDecoration(labelText: 'Tax Rate (%)'), keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _items[index] = InvoiceItemModel(
                  id: item.id,
                  invoiceId: item.invoiceId,
                  productId: item.productId,
                  name: item.name,
                  description: item.description,
                  quantity: double.tryParse(qtyCtrl.text) ?? 1.0,
                  unitPrice: double.tryParse(priceCtrl.text) ?? 0.0,
                  taxRate: double.tryParse(taxCtrl.text) ?? 0.0,
                  total: 0, // Not used strictly directly since we calc it
                );
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, String symbol, {bool isTotal = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? null : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          CurrencyFormatter.format(amount, symbol: symbol),
          style: TextStyle(
            color: isTotal ? AppColors.accentBlue : null,
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
