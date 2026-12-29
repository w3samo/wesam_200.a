import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class CloseTenderPage extends StatefulWidget {
  final int tenderId;
  final TenderModel? tender;

  const CloseTenderPage({super.key, required this.tenderId, this.tender});

  @override
  State<CloseTenderPage> createState() => _CloseTenderPageState();
}

class _CloseTenderPageState extends State<CloseTenderPage> {
  final TenderService _tenderService = TenderService();

  TenderModel? _tender;
  String _completionNotes = '';
  int _rating = 5;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadTender();
  }

  Future<void> _loadTender() async {
    try {
      TenderModel tender;
      if (widget.tender != null) {
        tender = widget.tender!;
      } else {
        tender = await _tenderService.getTenderDetails(widget.tenderId);
      }

      setState(() {
        _tender = tender;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildRatingStars() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.rateProvider(context), // âœ…
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return IconButton(
              onPressed: () {
                setState(() {
                  _rating = index + 1;
                });
              },
              icon: Icon(
                index < _rating ? Icons.star : Icons.star_border,
                size: 40,
                color: AppColors.warning,
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Align(
          child: Text(
            '$_rating / 5',
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.warning,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.completionNotes(context), // âœ…
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            hintText: AppStrings.completionNotesHint(context), // âœ…
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: AppColors.white,
          ),
          maxLines: 5,
          onChanged: (value) => _completionNotes = value,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.completionNotesDesc(context), // âœ…
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildTenderInfo() {
    if (_tender == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.tenderInfo(context), // âœ…
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tender!.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppStrings.budget(context)}: ${_tender!.budget} شيكل', // âœ…
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.success),
                  ),
                  child: Text(
                    AppStrings.readyToClose(context), // âœ…
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinningBidInfo() {
    final winningBid = _tender?.winningBid;
    if (winningBid == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.winningProvider(context), // âœ…
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(Icons.person, color: AppColors.primary),
              ),
              title: Text(
                winningBid.user?.name ?? AppStrings.provider(context), // âœ…
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              subtitle: Text(
                '${AppStrings.amount(context)}: ${winningBid.financialAmount} شيكل | ${AppStrings.duration(context)}: ${winningBid.durationDays} ${AppStrings.days(context)}', // âœ…
                style: const TextStyle(color: AppColors.gray),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitCloseTender() async {
    if (_completionNotes.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.completionNotesRequired(context)), // âœ…
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = '';
    });

    try {
      final result = await _tenderService.closeProjectTender(
        tenderId: widget.tenderId,
        completionNotes: _completionNotes,
        rating: _rating,
      );

      setState(() {
        _isSubmitting = false;
      });

      if (result['success'] == true) {
        if (!mounted) return;
        // ط¥ط´ط¹ط§ط± ط§ظ„ظ†ط¬ط§ط­
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                result['message'] ?? AppStrings.tenderClosed(context)), // âœ…
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );

        // ط§ظ„ط¹ظˆط¯ط© ظ„ظ„ط®ظ„ظپ ظ…ط¹ طھط­ط¯ظٹط«
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          Navigator.of(context).pop(true);
        });
      } else {
        if (!mounted) return;
        throw Exception(
            result['message'] ?? AppStrings.unknownError(context)); // âœ…
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error(context)}: $e'), // âœ…
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.closeTender(context), // âœ…
        showBackButton: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tender == null
              ? Center(child: Text(_errorMessage))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTenderInfo(),
          const SizedBox(height: 20),
          _buildWinningBidInfo(),
          const SizedBox(height: 20),
          _buildRatingStars(),
          const SizedBox(height: 30),
          _buildCompletionForm(),
          const SizedBox(height: 40),

          // ط²ط± ط§ظ„ط¥ظ†ظ‡ط§ط،
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitCloseTender,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: AppColors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: _isSubmitting
                ? const CircularProgressIndicator(color: AppColors.white)
                : Text(
                    AppStrings.closeTender(context), // âœ…
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),

          // ط²ط± ط§ظ„ط¥ظ„ط؛ط§ط،
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.error),
              minimumSize: const Size(double.infinity, 50),
            ),
            child: Text(
              AppStrings.cancel(context), // âœ…
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
