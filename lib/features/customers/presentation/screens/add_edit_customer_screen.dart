import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../providers/customers_provider.dart';

class AddEditCustomerScreen extends ConsumerStatefulWidget {
  const AddEditCustomerScreen({super.key, this.customerId});
  final String? customerId;

  @override
  ConsumerState<AddEditCustomerScreen> createState() => _AddEditCustomerScreenState();
}

class _AddEditCustomerScreenState extends ConsumerState<AddEditCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameCtrl;
  late TextEditingController _companyCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _taxCtrl;
  late TextEditingController _notesCtrl;

  bool _isLoading = false;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _companyCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _taxCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    
    if (widget.customerId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadCustomer());
    } else {
      _isInit = true;
    }
  }

  Future<void> _loadCustomer() async {
    final customer = await ref.read(customerProvider(widget.customerId!).future);
    if (customer != null && mounted) {
      setState(() {
        _nameCtrl.text = customer.name;
        _companyCtrl.text = customer.company;
        _emailCtrl.text = customer.email;
        _phoneCtrl.text = customer.phone;
        _addressCtrl.text = customer.address;
        _taxCtrl.text = customer.taxNumber;
        _notesCtrl.text = customer.notes;
        _isInit = true;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _taxCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    
    try {
      if (widget.customerId == null) {
        await ref.read(customersProvider.notifier).addCustomer(
          name: _nameCtrl.text.trim(),
          company: _companyCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          taxNumber: _taxCtrl.text.trim(),
          notes: _notesCtrl.text.trim(),
        );
      } else {
        final existing = await ref.read(customerProvider(widget.customerId!).future);
        if (existing != null) {
          final updated = existing.copyWith(
            name: _nameCtrl.text.trim(),
            company: _companyCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            address: _addressCtrl.text.trim(),
            taxNumber: _taxCtrl.text.trim(),
            notes: _notesCtrl.text.trim(),
          );
          await ref.read(customersProvider.notifier).updateCustomer(updated);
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
    final isEdit = widget.customerId != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(title: isEdit ? 'Edit Customer' : 'New Customer'),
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
                            const Text('Contact Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            _buildField(controller: _nameCtrl, label: 'Full Name *', icon: Icons.person_outline, validator: (v) => Validators.required(v, 'Name')),
                            const SizedBox(height: 16),
                            _buildField(controller: _companyCtrl, label: 'Company Name', icon: Icons.business_outlined),
                            const SizedBox(height: 16),
                            _buildField(controller: _emailCtrl, label: 'Email', icon: Icons.email_outlined, type: TextInputType.emailAddress, validator: Validators.email),
                            const SizedBox(height: 16),
                            _buildField(controller: _phoneCtrl, label: 'Phone', icon: Icons.phone_outlined, type: TextInputType.phone),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassContainer(
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Billing Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            _buildField(controller: _addressCtrl, label: 'Address', icon: Icons.location_on_outlined, maxLines: 3),
                            const SizedBox(height: 16),
                            _buildField(controller: _taxCtrl, label: 'Tax/VAT Number', icon: Icons.receipt_long_outlined),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassContainer(
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Additional Notes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            _buildField(controller: _notesCtrl, label: 'Notes (Private)', icon: Icons.note_alt_outlined, maxLines: 3),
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
                              : const Text('Save Customer'),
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }
}
