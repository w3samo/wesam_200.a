import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/features/tenders/data/tender_repository.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/services/tender_service.dart';

class CompanyTendersPage extends StatefulWidget {
  const CompanyTendersPage({super.key});

  @override
  State<CompanyTendersPage> createState() => _CompanyTendersPageState();
}

class _CompanyTendersPageState extends State<CompanyTendersPage> {
  final TenderRepository _tenderRepository = TenderRepository();
  
  List<TenderModel> _tenders = [];
  List<TenderModel> _filteredTenders = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedStatus = 'all';
  
  final List<String> _statusOptions = [
    'all',
    'open',
    'closed',
    'pending',
    'completed',
  ];

  void _testAPI() async {
    try {
      print('🧪 بدء اختبار API المناقصات...');

      // اختبر مع TenderRepository
      final repo = TenderRepository();
      final tenders = await repo.getMyTenders();
      print('📊 TenderRepository نتائج: ${tenders.length} مناقصة');

      // اختبر مع TenderService
      final service = TenderService();
      final serviceTenders = await service.getMyTenders();
      print('📊 TenderService نتائج: ${serviceTenders.length} مناقصة');

      // طباعة بعض البيانات
      if (tenders.isNotEmpty) {
        print('📋 أول مناقصة:');
        print('   العنوان: ${tenders.first.title}');
        print('   الميزانية: ${tenders.first.budget}');
        print('   الحالة: ${tenders.first.status}');
        print('   الأيام المتبقية: ${tenders.first.daysLeft}');
      }

      // جرب API مباشرة
      final apiClient = ApiClient();
      final response = await apiClient.get('/api/my-tenders');
      print('📊 API Response Status: ${response.statusCode}');
      print('📊 API Response Structure:');
      print('   success: ${response.data['success']}');
      print('   message: ${response.data['message']}');

      if (response.data['data'] != null) {
        if (response.data['data'] is List) {
          print('   data type: List (${response.data['data'].length} items)');
        } else if (response.data['data'] is Map) {
          print('   data type: Map');
          if (response.data['data']['data'] is List) {
            print('   data.data type: List (${response.data['data']['data'].length} items)');
          }
        }
      }

    } catch (e) {
      print('❌ خطأ في اختبار API: $e');
    }
  }

// في initState، أضف:
  @override
  void initState() {
    super.initState();
    _loadTenders();

    // اختبار API بعد تحميل الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testAPI();
    });
  }
  void _navigateToTenderBids(int tenderId) {
    context.push('/company/tenders/$tenderId/bids');
  }
  Future<void> _loadTenders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final tenders = await _tenderRepository.getMyTenders();
      setState(() {
        _tenders = tenders;
        _filteredTenders = tenders;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading tenders: $e');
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

    // تطبيق فلتر الحالة
    if (_selectedStatus != 'all') {
      filtered = filtered.where((tender) => tender.status == _selectedStatus).toList();
    }

    setState(() {
      _filteredTenders = filtered;
    });
  }

  void _navigateToCreateTender() {
    context.push('/company/tenders/create');
  }

  void _navigateToTenderDetails(TenderModel tender) {
    context.push('/company/tenders/${tender.id}');
  }

  void _editTender(TenderModel tender) {
    context.push('/company/tenders/${tender.id}/edit');
  }

  Future<void> _deleteTender(TenderModel tender) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف المناقصة "${tender.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _tenderRepository.deleteTender(tender.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حذف المناقصة بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadTenders();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل حذف المناقصة: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    await _loadTenders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'مناقصاتي',
        showBackButton: true,
        onBackPressed: () => context.pop(),

      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.white,
            child: Column(
              children: [
                // Search Field
                TextField(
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
                
                const SizedBox(height: 12),
                
                // Status Filter
                SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _statusOptions.map((status) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            _getStatusText(status),
                            style: TextStyle(
                              color: _selectedStatus == status
                                  ? AppColors.white
                                  : AppColors.gray,
                            ),
                          ),
                          selected: _selectedStatus == status,
                          onSelected: (selected) {
                            setState(() {
                              _selectedStatus = selected ? status : 'all';
                            });
                            _filterTenders();
                          },
                          backgroundColor: AppColors.white,
                          selectedColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: _selectedStatus == status
                                  ? AppColors.primary
                                  : AppColors.lightGray,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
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
                          title: 'لا توجد مناقصات',
                          subtitle: _tenders.isEmpty
                              ? 'أنشئ أول مناقصة لك'
                              : 'لم يتم العثور على مناقصات تطابق البحث',
                          actionText: _tenders.isEmpty ? 'إنشاء مناقصة' : null,
                          onAction: _tenders.isEmpty ? _navigateToCreateTender : null,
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
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreateTender,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.white),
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
      child: InkWell(
        onTap: () => _navigateToTenderDetails(tender),
        borderRadius: BorderRadius.circular(12),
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
                      color: _getStatusColor(tender.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(tender.status),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(tender.status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              Text(
                tender.description.length > 100
                    ? '${tender.description.substring(0, 100)}...'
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
                    Icons.attach_money_outlined,
                    '${tender.budget.toStringAsFixed(0)} ₪',
                  ),
                  const SizedBox(width: 16),
                  _buildTenderInfo(
                    Icons.calendar_today_outlined,
                    '${tender.daysLeft} يوم',
                  ),
                ],
              ),

              // في قسم الأزرار في _buildTenderCard، أضف:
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
                    child: OutlinedButton(
                      onPressed: () => _editTender(tender),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      child: const Text('تعديل'),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // 🔥 **زر جديد: عروض المناقصة**
                  if (tender.isActive && tender.bidsCount != null && tender.bidsCount! > 0)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _navigateToTenderBids(tender.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          minimumSize: const Size(0, 40),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.request_quote, size: 16),
                            SizedBox(width: 4),
                            Text('العروض'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTenderInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open':
      case 'active':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'closed':
      case 'completed':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'open':
        return 'مفتوحة';
      case 'active':
        return 'نشطة';
      case 'pending':
        return 'قيد المراجعة';
      case 'closed':
        return 'مغلقة';
      case 'completed':
        return 'مكتملة';
      case 'all':
        return 'الكل';
      default:
        return status;
    }
  }
}