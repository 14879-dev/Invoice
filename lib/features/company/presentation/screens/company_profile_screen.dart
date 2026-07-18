import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/company_model.dart';
import '../providers/company_provider.dart';
import 'signature_screen.dart';

class CompanyProfileScreen extends ConsumerStatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  ConsumerState<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends ConsumerState<CompanyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _businessNameCtrl;
  late TextEditingController _ownerNameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _websiteCtrl;
  late TextEditingController _taxNumberCtrl;
  late TextEditingController _currencyCtrl;
  late TextEditingController _currencySymbolCtrl;

  String? _logoPath;
  String? _signaturePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _businessNameCtrl = TextEditingController();
    _ownerNameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _websiteCtrl = TextEditingController();
    _taxNumberCtrl = TextEditingController();
    _currencyCtrl = TextEditingController();
    _currencySymbolCtrl = TextEditingController();
    
    // Defer populating fields until after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _populateFields();
    });
  }

  void _populateFields() {
    final company = ref.read(companyProvider).valueOrNull;
    if (company != null) {
      _businessNameCtrl.text = company.businessName;
      _ownerNameCtrl.text = company.ownerName;
      _emailCtrl.text = company.email;
      _phoneCtrl.text = company.phone;
      _addressCtrl.text = company.address;
      _websiteCtrl.text = company.website;
      _taxNumberCtrl.text = company.taxNumber;
      _currencyCtrl.text = company.currency;
      _currencySymbolCtrl.text = company.currencySymbol;
      setState(() {
        _logoPath = company.logoPath;
        _signaturePath = company.signaturePath;
      });
    }
  }

  @override
  void dispose() {
    _businessNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _websiteCtrl.dispose();
    _taxNumberCtrl.dispose();
    _currencyCtrl.dispose();
    _currencySymbolCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    
    if (pickedFile != null) {
      // Move to local app directory
      final dir = await getApplicationDocumentsDirectory();
      final ext = pickedFile.path.split('.').last;
      final newPath = '${dir.path}/logo_${const Uuid().v4()}.$ext';
      final savedImage = await File(pickedFile.path).copy(newPath);
      
      setState(() {
        _logoPath = savedImage.path;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = ref.read(authStateProvider).valueOrNull;
      if (user == null) throw Exception('No user found');
      
      final currentCompany = ref.read(companyProvider).valueOrNull;
      
      final company = CompanyModel(
        id: currentCompany?.id ?? const Uuid().v4(),
        userId: user.id,
        businessName: _businessNameCtrl.text.trim(),
        ownerName: _ownerNameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        website: _websiteCtrl.text.trim(),
        taxNumber: _taxNumberCtrl.text.trim(),
        logoPath: _logoPath,
        signaturePath: _signaturePath,
        createdAt: currentCompany?.createdAt ?? DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        currency: _currencyCtrl.text.trim().isEmpty ? 'USD' : _currencyCtrl.text.trim().toUpperCase(),
        currencySymbol: _currencySymbolCtrl.text.trim().isEmpty ? '\$' : _currencySymbolCtrl.text.trim(),
        invoicePrefix: currentCompany?.invoicePrefix ?? 'INV',
        invoicePadding: currentCompany?.invoicePadding ?? 4,
        nextInvoiceNumber: currentCompany?.nextInvoiceNumber ?? 1,
        defaultTaxRate: currentCompany?.defaultTaxRate ?? 0.0,
        defaultTaxName: currentCompany?.defaultTaxName ?? 'Tax',
        termsConditions: currentCompany?.termsConditions ?? '',
      );

      await ref.read(companyProvider.notifier).save(company);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Company profile saved successfully'), backgroundColor: AppColors.mintGreen),
        );
        context.pop();
      }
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
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const GlassAppBar(title: 'Company Profile'),
      body: AppGradientBackground(
        child: ref.watch(companyProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (_) => _buildForm(isDark),
        ),
      ),
    );
  }

  Widget _buildForm(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Logo Picker
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.navySurface : AppColors.lightCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.glassBorder),
                    image: _logoPath != null
                        ? DecorationImage(image: FileImage(File(_logoPath!)), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _logoPath == null
                      ? const Icon(Icons.add_a_photo_outlined, color: AppColors.textSecondaryDark, size: 32)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Business Logo', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13)),
            const SizedBox(height: 24),
            
            GlassContainer(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Basic Information'),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _businessNameCtrl, label: 'Business Name', icon: Icons.business, validator: (v) => Validators.required(v, 'Business Name')),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _ownerNameCtrl, label: 'Owner Name', icon: Icons.person_outline),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            GlassContainer(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Contact Details'),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _emailCtrl, label: 'Email', icon: Icons.email_outlined, type: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _phoneCtrl, label: 'Phone', icon: Icons.phone_outlined, type: TextInputType.phone),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _websiteCtrl, label: 'Website', icon: Icons.language_outlined, type: TextInputType.url),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _addressCtrl, label: 'Address', icon: Icons.location_on_outlined, maxLines: 3),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            GlassContainer(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Currency Settings'),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _currencyCtrl, label: 'Currency Code (e.g. USD, PKR)', icon: Icons.payments_outlined),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _currencySymbolCtrl, label: 'Currency Symbol (e.g. \$, Rs)', icon: Icons.money_outlined),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            GlassContainer(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Legal & Tax'),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _taxNumberCtrl, label: 'Tax/VAT Number', icon: Icons.receipt_long_outlined),
                  const SizedBox(height: 16),
                  const Text('Digital Signature', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final path = await Navigator.push(context, MaterialPageRoute(builder: (_) => const SignatureScreen()));
                      if (path != null) {
                        setState(() => _signaturePath = path as String);
                      }
                    },
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.navySurface : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: _signaturePath != null
                          ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(_signaturePath!), fit: BoxFit.contain))
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.draw_outlined, color: AppColors.accentBlue, size: 32),
                                SizedBox(height: 8),
                                Text('Tap to sign', style: TextStyle(color: AppColors.accentBlue, fontWeight: FontWeight.w500)),
                              ],
                            ),
                    ),
                  ),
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
                    : const Text('Save Profile'),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }

  Widget _buildTextField({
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
