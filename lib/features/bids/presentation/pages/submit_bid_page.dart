// lib/features/bids/presentation/pages/submit_bid_page.dart
import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class SubmitBidPage extends StatefulWidget {
  final int tenderId;

  const SubmitBidPage({super.key, required this.tenderId});

  @override
  State<SubmitBidPage> createState() => _SubmitBidPageState();
}

class _SubmitBidPageState extends State<SubmitBidPage> {
  final BidService _bidService = BidService();
  final TenderService _tenderService = TenderService();
  final _formKey = GlobalKey<FormState>();

  TenderModel? _tender;
  bool _isLoading = true;
  bool _isSubmitting = false;

  // Form Controllers
  final _financialAmountController = TextEditingController();
  final _technicalProposalController = TextEditingController();
  final _durationDaysController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTenderDetails();
  }

  Future<void> _loadTenderDetails() async {
    try {
      final tender = await _tenderService.getTenderDetails(widget.tenderId);
      setState(() {
        _tender = tender;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading tender details: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _submitBid() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _bidService.submitBid(
        widget.tenderId,
        double.parse(_financialAmountController.text),
        _technicalProposalController.text,
        int.parse(_durationDaysController.text),
        _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تقديم العرض بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      print('Error submitting bid: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  void dispose() {
    _financialAmountController.dispose();
    _technicalProposalController.dispose();
    _durationDaysController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'تقديم عرض',
        showBackButton: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tender == null
          ? const Center(child: Text('لم يتم العثور على المناقصة'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tender Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tender!.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'ميزانية المناقصة: ${_tender!.budget.toStringAsFixed(0)} ₪',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'المكان: ${_tender!.location}',
                        style: TextStyle(
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Financial Amount
              TextFormField(
                controller: _financialAmountController,
                decoration: const InputDecoration(
                  labelText: 'القيمة المالية (₪)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال القيمة المالية';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'يرجى إدخال رقم صحيح';
                  }
                  if (amount > (_tender!.budget * 1.5)) {
                    return 'القيمة المالية كبيرة جداً';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Duration Days
              TextFormField(
                controller: _durationDaysController,
                decoration: const InputDecoration(
                  labelText: 'مدة التنفيذ (أيام)',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال مدة التنفيذ';
                  }
                  if (int.tryParse(value) == null) {
                    return 'يرجى إدخال رقم صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Technical Proposal
              TextFormField(
                controller: _technicalProposalController,
                decoration: const InputDecoration(
                  labelText: 'العرض التقني',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال العرض التقني';
                  }
                  if (value.length < 50) {
                    return 'العرض التقني يجب أن يكون تفصيلياً (50 حرف على الأقل)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Notes (Optional)
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات إضافية (اختياري)',
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitBid,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text(
                    'تقديم العرض',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}