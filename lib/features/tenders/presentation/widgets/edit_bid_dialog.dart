// lib/features/tenders/presentation/widgets/edit_bid_dialog.dart

import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';

class EditBidDialog extends StatefulWidget {
  final TenderModel tender;
  final BidModel bid;

  const EditBidDialog({super.key, required this.tender, required this.bid});

  @override
  State<EditBidDialog> createState() => _EditBidDialogState();
}

class _EditBidDialogState extends State<EditBidDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _financialController;
  late final TextEditingController _durationController;
  late final TextEditingController _proposalController;
  late final TextEditingController _notesController;
  String _currency = 'ILS';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _financialController = TextEditingController(
      text: widget.bid.financialAmount.toString(),
    );
    _durationController = TextEditingController(
      text: widget.bid.durationDays.toString(),
    );
    _proposalController = TextEditingController(
      text: widget.bid.technicalProposal,
    );
    _notesController = TextEditingController(
      text: widget.bid.notes,
    );
    _currency = widget.bid.currency ?? 'ILS';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'تعديل العرض',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // معلومات المناقصة
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.tender.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الميزانية: ${widget.tender.budget.toStringAsFixed(0)} شيكل',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // اختيار العملة
                  Row(
                    children: [
                      Expanded(
                        child: _buildCurrencyButton('ILS', 'شيكل'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildCurrencyButton('USD', 'دولار'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // المبلغ
                  TextFormField(
                    controller: _financialController,
                    decoration: InputDecoration(
                      labelText: 'المبلغ ($_currency)',
                      prefixIcon: const Icon(Icons.attach_money),
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'الرجاء إدخال المبلغ';
                      }
                      final amount = double.tryParse(value);
                      if (amount == null) {
                        return 'الرجاء إدخال رقم صحيح';
                      }
                      if (amount <= 0) {
                        return 'المبلغ يجب أن يكون أكبر من صفر';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // المدة
                  TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'مدة التنفيذ (بالأيام)',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'الرجاء إدخال المدة';
                      }
                      final days = int.tryParse(value);
                      if (days == null) {
                        return 'الرجاء إدخال رقم صحيح';
                      }
                      if (days < 1) {
                        return 'المدة يجب أن تكون يومًا واحدًا على الأقل';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // المقترح الفني
                  TextFormField(
                    controller: _proposalController,
                    decoration: const InputDecoration(
                      labelText: 'المقترح الفني',
                      prefixIcon: Icon(Icons.description),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 4,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'الرجاء إدخال المقترح الفني';
                      }
                      if (value.length < 50) {
                        return 'المقترح الفني يجب أن يكون 50 حرفًا على الأقل';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ملاحظات (اختياري)
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات إضافية (اختياري)',
                      prefixIcon: Icon(Icons.note),
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),

                  // أزرار
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text('إلغاء'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _updateBid,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('تحديث'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyButton(String value, String label) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _currency = value;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _currency == value
            ? AppColors.primary
            : AppColors.gray.withValues(alpha: 0.2),
        foregroundColor: _currency == value ? Colors.white : AppColors.gray,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(label),
    );
  }

  Future<void> _updateBid() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final bidService = BidService();
      final updatedBid = await bidService.updateBid(
        bidId: widget.bid.id,
        financialAmount: double.parse(_financialController.text),
        durationDays: int.parse(_durationController.text),
        technicalProposal: _proposalController.text,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        currency: _currency,
      );

      if (mounted) {
        Navigator.pop(context, updatedBid);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _financialController.dispose();
    _durationController.dispose();
    _proposalController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
