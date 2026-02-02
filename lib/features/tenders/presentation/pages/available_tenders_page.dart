// lib/features/tenders/presentation/pages/available_tenders_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class AvailableTendersPage extends StatefulWidget {
  const AvailableTendersPage({super.key});

  @override
  State<AvailableTendersPage> createState() => _AvailableTendersPageState();
}

class _AvailableTendersPageState extends State<AvailableTendersPage> {
  final TenderService _tenderService = TenderService();
  final ScrollController _scrollController = ScrollController();

  List<TenderModel> _tenders = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String _searchQuery = '';
  int _currentPage = 1;
  bool _hasMore = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTenders();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadTenders({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _errorMessage = null;
    }

    if (!_hasMore && !refresh) return;

    if (!refresh) {
      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      final tenders = await _tenderService.getAllTenders(
        status: 'open',
        page: _currentPage,
      );

      setState(() {
        if (refresh) {
          _tenders = tenders;
        } else {
          _tenders.addAll(tenders);
        }

        _hasMore = tenders.length >= 10;
        if (tenders.isNotEmpty) {
          _currentPage++;
        }

        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });

      if (refresh) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (_hasMore && !_isLoadingMore) {
        _loadTenders();
      }
    }
  }

  List<TenderModel> get _filteredTenders {
    if (_searchQuery.isEmpty) return _tenders;
    return _tenders.where((tender) {
      return tender.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (tender.companyName ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
          tender.location.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _navigateToTenderDetails(int tenderId) {
    context.push('/provider/tenders/$tenderId');
  }

  void _navigateToSubmitBid(int tenderId) {
    context.push('/provider/tenders/$tenderId/submit-bid');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'المناقصات المتاحة',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: '🔍 ابحث عن مناقصة...',
                  hintStyle: const TextStyle(color: AppColors.gray),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.gray),
                    onPressed: () => setState(() => _searchQuery = ''),
                  )
                      : null,
                ),
              ),
            ),
          ),

          // Error Message
          if (_errorMessage != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'حدث خطأ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _loadTenders(refresh: true),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),

          // Tenders List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadTenders(refresh: true),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredTenders.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 80,
                      color: AppColors.gray.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _searchQuery.isNotEmpty
                          ? 'لا توجد نتائج لبحثك'
                          : 'لا توجد مناقصات متاحة حالياً',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _filteredTenders.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _filteredTenders.length) {
                    return _buildLoadMoreButton();
                  }
                  final tender = _filteredTenders[index];
                  return _buildTenderCard(tender);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenderCard(TenderModel tender) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tender.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'شركة: ${tender.companyName ?? "غير معروف"}',
                        style: TextStyle(
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${tender.budget.toStringAsFixed(0)} ₪',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              tender.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.darkGray,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: AppColors.gray),
                const SizedBox(width: 4),
                Text(tender.location),
                const Spacer(),
                Icon(Icons.calendar_today, size: 16, color: AppColors.gray),
                const SizedBox(width: 4),
                Text('${tender.daysLeft} يوم متبقي'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _navigateToTenderDetails(tender.id);
                    },
                    child: const Text('تفاصيل'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _navigateToSubmitBid(tender.id);
                    },
                    child: const Text('تقديم عرض'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _isLoadingMore
            ? const CircularProgressIndicator()
            : ElevatedButton(
          onPressed: () => _loadTenders(),
          child: const Text('تحميل المزيد'),
        ),
      ),
    );
  }
}