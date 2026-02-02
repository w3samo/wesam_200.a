// lib/features/bids/presentation/pages/my_bids_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class MyBidsPage extends StatefulWidget {
  const MyBidsPage({super.key});

  @override
  State<MyBidsPage> createState() => _MyBidsPageState();
}

class _MyBidsPageState extends State<MyBidsPage> {
  final BidService _bidService = BidService();
  List<BidModel> _bids = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';
  final List<String> _statusFilters = ['all', 'pending', 'accepted', 'rejected'];

  @override
  void initState() {
    super.initState();
    _loadBids();
  }

  Future<void> _loadBids() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final bids = await _bidService.getProviderBids(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
      );

      setState(() {
        _bids = bids;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading bids: $e');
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

  List<BidModel> get _filteredBids {
    if (_selectedStatus == 'all') return _bids;
    return _bids.where((bid) => bid.status == _selectedStatus).toList();
  }

  void _navigateToBidDetails(int bidId) {
    context.push('/provider/bids/$bidId');
  }

  void _navigateToTenderDetails(int tenderId) {
    context.push('/provider/tenders/$tenderId');
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'قيد المراجعة';
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'عروضي',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Status Filters
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _statusFilters.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        status == 'all' ? 'الكل' : _getStatusText(status),
                      ),
                      selected: _selectedStatus == status,
                      onSelected: (selected) {
                        setState(() {
                          _selectedStatus = status;
                        });
                        _loadBids();
                      },
                      selectedColor: status == 'all'
                          ? AppColors.primary
                          : _getStatusColor(status),
                      checkmarkColor: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Bids List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadBids,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredBids.isEmpty
                  ? const Center(
                child: Text('لا توجد عروض'),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredBids.length,
                itemBuilder: (context, index) {
                  final bid = _filteredBids[index];
                  return _buildBidCard(bid);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidCard(BidModel bid) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _navigateToBidDetails(bid.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Status Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getStatusColor(bid.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  _getStatusIcon(bid.status),
                  color: _getStatusColor(bid.status),
                ),
              ),
              const SizedBox(width: 16),

              // Bid Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bid.tender?.title ?? 'مناقصة غير معروفة',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${bid.financialAmount.toStringAsFixed(0)} ₪',
                      style: TextStyle(
                        color: AppColors.gray,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مدة التنفيذ: ${bid.durationDays} يوم',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),

              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(bid.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(bid.status),
                  style: TextStyle(
                    color: _getStatusColor(bid.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'accepted':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}