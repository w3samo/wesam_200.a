import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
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
  Timer? _refreshTimer;

  List<TenderModel> _tenders = [];
  List<TenderModel> _filteredTenders = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedSector = 'all';

  // فلترة إضافية
  double _minBudget = 0;
  double _maxBudget = 1000000;
  String _selectedLocation = '';

  static const Map<String, String> _sectorLabels = {
    'all': 'كل القطاعات',
    'construction': 'المقاولات',
    'food_relief': 'الإغاثة الغذائية',
    'health': 'الصحة',
    'wash': 'المياه والصحة العامة (WASH)',
    'logistics': 'الخدمات اللوجستية',
    'energy': 'الطاقة',
    'consulting': 'الاستشارات',
    'tech_stationery': 'التكنولوجيا والقرطاسية',
  };

  static const Map<String, List<String>> _sectorKeywords = {
    'construction': ['إعمار', 'صيانة', 'آبار مياه', 'طرق', 'مقاولات', 'إنشاء'],
    'food_relief': [
      'سلال تموينية',
      'طروود خضار',
      'وجبات',
      'إغاثة',
      'مواد غذائية'
    ],
    'health': ['أدوية', 'مستهلكات طبية', 'أجهزة', 'طبي', 'صحي'],
    'wash': ['صيانة شبكات', 'تنظيف', 'توريد صهاريج', 'مياه', 'صرف صحي'],
    'logistics': ['شحن', 'نقل', 'تخزين', 'تأجير معدات', 'لوجستي'],
    'energy': ['أنظمة الطاقة الشمسية', 'طاقة شمسية', 'ألواح شمسية', 'طاقة'],
    'consulting': ['خدمات قانونية', 'تدقيق مالي', 'دراسات جدوى', 'استشارات'],
    'tech_stationery': [
      'أجهزة مكتبية',
      'برمجيات',
      'أثاث مكتبي',
      'قرطاسية',
      'تكنولوجيا'
    ],
  };

  String _detectSectorKey(TenderModel tender) {
    final text =
        '${tender.title} ${tender.description} ${tender.categoryName ?? ''}'
            .toLowerCase();

    for (final entry in _sectorKeywords.entries) {
      for (final keyword in entry.value) {
        if (text.contains(keyword.toLowerCase())) {
          return entry.key;
        }
      }
    }

    return 'all';
  }

  @override
  void initState() {
    super.initState();
    _loadTenders();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        _loadTenders();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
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
    } catch (e) {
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
        return tender.title
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            tender.description
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            tender.location.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // تطبيق فلتر الميزانية
    filtered = filtered.where((tender) {
      return tender.budget >= _minBudget && tender.budget <= _maxBudget;
    }).toList();

    // تطبيق فلتر الموقع
    if (_selectedLocation.isNotEmpty) {
      filtered = filtered
          .where((tender) => tender.location
              .toLowerCase()
              .contains(_selectedLocation.toLowerCase()))
          .toList();
    }

    if (_selectedSector != 'all') {
      filtered = filtered
          .where((tender) => _detectSectorKey(tender) == _selectedSector)
          .toList();
    }

    setState(() {
      _filteredTenders = filtered;
    });
  }

  Future<void> _navigateToTenderDetails(TenderModel tender) async {
    await context.push('/provider/tenders/${tender.id}');
    if (mounted) {
      await _refreshData();
    }
  }

  Future<void> _navigateToSubmitBid(TenderModel tender) async {
    await context.push('/provider/tenders/${tender.id}/submit-bid');
    if (mounted) {
      await _refreshData();
    }
  }

  Future<void> _refreshData() async {
    await _loadTenders();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.filterTenders(context)), // ✅
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // فلترة الميزانية
              Text(
                AppStrings.budgetRange(context), // ✅
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: AppStrings.minBudget(context), // ✅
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
                        labelText: AppStrings.maxBudget(context), // ✅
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
                  labelText: AppStrings.location(context), // ✅
                  hintText: AppStrings.enterCity(context), // ✅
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
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          ElevatedButton(
            onPressed: () {
              _filterTenders();
              Navigator.of(context).pop();
            },
            child: Text(AppStrings.applyFilter(context)), // ✅
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: CustomAppBar(
        title: AppStrings.availableTenders(context), // ✅
        showBackButton: true,
        onBackPressed: () => context.pop(),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            onPressed: _showFilterDialog,
            tooltip: AppStrings.filter(context), // ✅
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -70,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.10),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: AppColors.white,
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                        _filterTenders();
                      },
                      decoration: InputDecoration(
                        hintText: AppStrings.searchTenders(context), // ✅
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: AppColors.white,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.tendersCount(
                              context, _filteredTenders.length), // ✅
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.gray,
                          ),
                        ),
                        if (_minBudget > 0 ||
                            _maxBudget < 1000000 ||
                            _selectedLocation.isNotEmpty)
                          Chip(
                            label: Text(AppStrings.filtered(context)), // ✅
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.1),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    color: AppColors.white,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _sectorLabels.entries.map((entry) {
                          final isSelected = _selectedSector == entry.key;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(entry.value),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedSector = entry.key;
                                });
                                _filterTenders();
                              },
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.2),
                              backgroundColor: AppColors.background,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.gray,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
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
                                  title: AppStrings.noTendersAvailable(
                                      context), // ✅
                                  subtitle: _tenders.isEmpty
                                      ? AppStrings.noOpenTenders(context) // ✅
                                      : AppStrings.noSearchResults(
                                          context), // ✅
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenderCard(TenderModel tender) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                      fontSize: 15,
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
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tender.formattedBudget,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (tender.companyName != null && tender.companyName!.isNotEmpty)
              Row(
                children: [
                  const Icon(
                    Icons.business_outlined,
                    size: 14,
                    color: AppColors.gray,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tender.companyName!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 6),
            Text(
              tender.description.length > 150
                  ? '${tender.description.substring(0, 150)}...'
                  : tender.description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.gray,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(
                    _sectorLabels[_detectSectorKey(tender)] ?? 'غير مصنف',
                  ),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  labelStyle: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _buildTenderInfo(
                  Icons.location_on_outlined,
                  tender.location,
                ),
                const SizedBox(width: 16),
                _buildTenderInfo(
                  Icons.calendar_today_outlined,
                  AppStrings.daysLeftFormat(context, tender.daysLeft), // ✅
                ),
                const SizedBox(width: 16),
                _buildTenderInfo(
                  Icons.request_quote_outlined,
                  AppStrings.bidsCountFormat(
                      context, tender.bidsCount ?? 0), // ✅
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _navigateToTenderDetails(tender),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    child: Text(AppStrings.details(context)), // ✅
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _navigateToSubmitBid(tender),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    child: Text(AppStrings.submitBid(context)), // ✅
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
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }
}
