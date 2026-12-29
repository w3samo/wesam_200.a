import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/features/bids/viewmodels/bids_viewmodel.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'dart:convert';
import '../../../../core/utils/storage.dart';

class SubmitBidPage extends StatefulWidget {
  final int tenderId;

  const SubmitBidPage({super.key, required this.tenderId});

  @override
  State<SubmitBidPage> createState() => _SubmitBidPageState();
}

class _SubmitBidPageState extends State<SubmitBidPage> {
  final BidService _bidService = BidService();
  final TenderService _tenderService = TenderService();
  final Storage _storage = Storage();
  final _formKey = GlobalKey<FormState>();

  TenderModel? _tender;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isVerified = false;
  bool _hasExistingBid = false;
  String _currency = 'ILS';

  final _financialAmountController = TextEditingController();
  final _technicalProposalController = TextEditingController();
  final _durationDaysController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTenderDetails();
    _checkVerificationAndBid();
  }

  Future<void> _checkVerificationAndBid() async {
    try {
      final userData = await _storage.getUserData();
      if (userData != null) {
        final user = jsonDecode(userData);
        final certificationStatus =
            user['certification_status']?.toString().toLowerCase();
        setState(() {
          _isVerified = user['is_verified'] == true ||
              user['is_verified'] == 1 ||
              user['is_certified'] == true ||
              user['is_certified'] == 1 ||
              certificationStatus == 'approved' ||
              certificationStatus == 'verified';
        });
      }

      final existingBid =
          await _bidService.getProviderBidForTender(widget.tenderId);
      if (existingBid != null) {
        setState(() {
          _hasExistingBid = true;
        });
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _loadTenderDetails() async {
    try {
      final tender = await _tenderService.getTenderDetails(widget.tenderId);
      setState(() {
        _tender = tender;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorOccurred(context)}: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _submitBid() async {
    if (!_isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن تقديم عرض قبل توثيق الحساب'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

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
        _currency,
      );

      if (mounted) {
        try {
          final bidsVM = Provider.of<BidsViewModel>(context, listen: false);
          await bidsVM.submitBid(
            tenderId: widget.tenderId,
            financialAmount: double.parse(_financialAmountController.text),
            technicalProposal: _technicalProposalController.text,
            durationDays: int.parse(_durationDaysController.text),
            notes:
                _notesController.text.isNotEmpty ? _notesController.text : null,
            currency: _currency,
          );
        } catch (e) {
          // Best-effort: failure is intentionally ignored here.
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تقديم العرض بنجاح!'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.replaceFirst('Exception: ', '');
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.submitBid(context),
        showBackButton: true,
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _tender == null
                  ? Center(child: Text(AppStrings.tenderNotFound(context)))
                  : LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 920),
                            child: _buildContent(
                              minHeight: constraints.maxHeight - 32,
                            ),
                          ),
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildContent({required double minHeight}) {
    if (!_isVerified) {
      return Center(
        child: DashboardSurfaceCard(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user,
                  size: 48, color: AppColors.warning),
              const SizedBox(height: 16),
              const Text(
                'تحقق من حسابك أولاً',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'يجب أن يكون حسابك موثقًا قبل تقديم أي عرض',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.gray),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppStrings.back(context)),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasExistingBid) {
      return Center(
        child: DashboardSurfaceCard(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 48, color: AppColors.info),
              const SizedBox(height: 16),
              const Text(
                'عرض موجود بالفعل',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'لديك عرض واحد فقط على هذه المناقصة. يمكنك تعديله أو حذفه',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.gray),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gray,
                      ),
                      child: Text(AppStrings.close(context)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/provider/bids');
                      },
                      child: const Text('عروضك'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardSurfaceCard(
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
                  Row(
                    children: [
                      Icon(
                        _isVerified ? Icons.verified : Icons.gpp_bad,
                        size: 18,
                        color:
                            _isVerified ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isVerified ? 'مزود موثّق' : 'مزود غير موثّق',
                        style: TextStyle(
                          color:
                              _isVerified ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppStrings.tenderBudget(context)}: ${_tender!.budget.toStringAsFixed(0)} ${_tender!.currency.toUpperCase()}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${AppStrings.location(context)}: ${_tender!.location}',
                    style: const TextStyle(
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'العملة',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _currency = 'ILS');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _currency == 'ILS'
                              ? AppColors.primary
                              : AppColors.gray.withValues(alpha: 0.2),
                          foregroundColor: _currency == 'ILS'
                              ? Colors.white
                              : AppColors.gray,
                        ),
                        child: const Text('ILS شيكل'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _currency = 'USD');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _currency == 'USD'
                              ? AppColors.primary
                              : AppColors.gray.withValues(alpha: 0.2),
                          foregroundColor: _currency == 'USD'
                              ? Colors.white
                              : AppColors.gray,
                        ),
                        child: const Text('USD دولار'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _financialAmountController,
              decoration: InputDecoration(
                labelText:
                    '${AppStrings.financialAmount(context)} ($_currency)',
                prefixIcon: const Icon(Icons.attach_money),
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.enterFinancialAmount(context);
                }
                final amount = double.tryParse(value);
                if (amount == null) {
                  return AppStrings.enterValidNumber(context);
                }
                if (amount > (_tender!.budget * 1.5)) {
                  return AppStrings.amountTooHigh(context);
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _durationDaysController,
              decoration: InputDecoration(
                labelText: AppStrings.executionDuration(context),
                prefixIcon: const Icon(Icons.calendar_today),
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.enterDuration(context);
                }
                if (int.tryParse(value) == null) {
                  return AppStrings.enterValidNumber(context);
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _technicalProposalController,
              decoration: InputDecoration(
                labelText: AppStrings.technicalProposal(context),
                prefixIcon: const Icon(Icons.description),
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppStrings.enterTechnicalProposal(context);
                }
                if (value.length < 50) {
                  return AppStrings.technicalProposalTooShort(context);
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: AppStrings.additionalNotes(context),
                prefixIcon: const Icon(Icons.note),
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBid,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor:
                      AppColors.primary.withValues(alpha: 0.5),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Text(
                        AppStrings.submitBid(context),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _financialAmountController.dispose();
    _technicalProposalController.dispose();
    _durationDaysController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
