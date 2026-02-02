import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/features/tenders/data/tender_repository.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';

class ProviderTendersPage extends StatefulWidget {
  const ProviderTendersPage({super.key});

  @override
  State<ProviderTendersPage> createState() => _ProviderTendersPageState();
}

class _ProviderTendersPageState extends State<ProviderTendersPage> {
  final TenderRepository _tenderRepository = TenderRepository();
  
  List<TenderModel> _tenders = [];
  List<TenderModel> _filteredTenders = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'all';
  
  // فلترة إضافية
  double _minBudget = 0;
  double _maxBudget = 1000000;
  String _selectedLocation = '';

  @override
  void initState() {
    super.initState();
    _loadTenders();
  }

  Future<void> _loadTenders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // جلب جميع المناقصات المفتوحة
      final tenders = await _tenderRepository.getAllTenders(
        status: 'open',
      );
      
      setState(() {
        _tenders = tenders;
        _filteredTenders = tenders;
        _isLoading = false;
      });
      
      print('✅ عدد المناقصات المحملة: ${tenders.length}');
    } catch (e) {
      print('❌ خطأ في تحميل المناقصات: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterTenders() {
    List<TenderModel> filtered = _tenders;

    // تطبيق فلتر البحث
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((tender) {
        return tender.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               tender.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               tender.location.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // تطبيق فلتر الميزانية
    filtered = filtered.where((tender) {
      return tender.budget >= _minBudget && tender.budget <= _maxBudget;
    }).toList();

    // تطبيق فلتر الموقع
    if (_selectedLocation.isNotEmpty) {
      filtered = filtered.where((tender) => 
          tender.location.toLowerCase().contains(_selectedLocation.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredTenders = filtered;
    });
  }

  void _navigateToTenderDetails(TenderModel tender) {
    context.push('/provider/tenders/${tender.id}');
  }

  void _navigateToSubmitBid(TenderModel tender) {
    context.push('/provider/tenders/${tender.id}/submit-bid');
  }

  Future<void> _refreshData() async {
    await _loadTenders();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فلترة المناقصات'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // فلترة الميزانية
              Text(
                'نطاق الميزانية (₪)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'الحد الأدنى',
                        hintText: '0',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        _minBudget = double.tryParse(value) ?? 0;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'الحد الأقصى',
                        hintText: '1000000',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        _maxBudget = double.tryParse(value) ?? 1000000;
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // فلترة الموقع
              TextField(
                decoration: InputDecoration(
                  labelText: 'الموقع',
                  hintText: 'أدخل اسم المدينة',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (value) {
                  _selectedLocation = value;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              _filterTenders();
              Navigator.of(context).pop();
            },
            child: const Text('تطبيق الفلترة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'المناقصات المتاحة',
        showBackButton: true,
        onBackPressed: () => context.pop(),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.white,
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                _filterTenders();
              },
              decoration: InputDecoration(
                hintText: 'ابحث في المناقصات...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          
          // Results Count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredTenders.length} مناقصة متاحة',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.gray,
                  ),
                ),
                if (_minBudget > 0 || _maxBudget < 1000000 || _selectedLocation.isNotEmpty)
                  Chip(
                    label: const Text('مفلترة'),
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                  ),
              ],
            ),
          ),
          
          // Tenders List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredTenders.isEmpty
                      ? EmptyState(
                          icon: Icons.assignment_outlined,
                          title: 'لا توجد مناقصات متاحة',
                          subtitle: _tenders.isEmpty
                              ? 'لا توجد مناقصات مفتوحة حالياً'
                              : 'لم يتم العثور على مناقصات تطابق البحث',
                          actionText: null,
                          onAction: null,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredTenders.length,
                          itemBuilder: (context, index) {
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
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    tender.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            if (tender.companyName != null && tender.companyName!.isNotEmpty)
              Row(
                children: [
                  Icon(
                    Icons.business_outlined,
                    size: 14,
                    color: AppColors.gray,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tender.companyName!,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            
            const SizedBox(height: 8),
            
            Text(
              tender.description.length > 150
                  ? '${tender.description.substring(0, 150)}...'
                  : tender.description,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.gray,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                _buildTenderInfo(
                  Icons.location_on_outlined,
                  tender.location,
                ),
                const SizedBox(width: 16),
                _buildTenderInfo(
                  Icons.calendar_today_outlined,
                  '${tender.daysLeft} يوم متبقي',
                ),
                const SizedBox(width: 16),
                _buildTenderInfo(
                  Icons.request_quote_outlined,
                  '${tender.bidsCount ?? 0} عرض',
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _navigateToTenderDetails(tender),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    child: const Text('تفاصيل'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _navigateToSubmitBid(tender),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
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

  Widget _buildTenderInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.gray,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }
}