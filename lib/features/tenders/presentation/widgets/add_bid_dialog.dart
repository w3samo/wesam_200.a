// lib/features/tenders/presentation/widgets/add_bid_dialog.dart

import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';

class AddBidDialog extends StatefulWidget {
  final TenderModel tender;

  const AddBidDialog({super.key, required this.tender});

  @override
  State<AddBidDialog> createState() => _AddBidDialogState();
}

class _AddBidDialogState extends State<AddBidDialog> {
  final _formKey = GlobalKey<FormState>();
  final _financialController = TextEditingController();
  final _durationController = TextEditingController();
  final _proposalController = TextEditingController();
  final _notesController = TextEditingController();
  String _currency = 'ILS';
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'تقديم عرض جديد',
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
                        onPressed:
                            _isSubmitting ? null : () => Navigator.pop(context),
                        child: const Text('إلغاء'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitBid,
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
                            : const Text('تقديم'),
                      ),
                    ),
                  ],
                ),
              ],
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

  Future<void> _submitBid() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final bidService = BidService();
      final bid = await bidService.submitBid(
        widget.tender.id,
        double.parse(_financialController.text),
        _proposalController.text,
        int.parse(_durationController.text),
        _notesController.text.isNotEmpty ? _notesController.text : null,
        _currency,
      );

      if (mounted) {
        Navigator.pop(context, bid);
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
