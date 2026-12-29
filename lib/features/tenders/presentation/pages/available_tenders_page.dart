import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

class AvailableTendersPage extends StatefulWidget {
  const AvailableTendersPage({super.key});

  @override
  State<AvailableTendersPage> createState() => _AvailableTendersPageState();
}

class _AvailableTendersPageState extends State<AvailableTendersPage> {
  final TenderService _tenderService = TenderService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _refreshTimer;

  List<TenderModel> _tenders = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String _searchQuery = '';
  String _selectedSector = 'all';
  int _currentPage = 1;
  bool _hasMore = true;
  String? _errorMessage;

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
      'طرود خضار',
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

  @override
  void initState() {
    super.initState();
    _loadTenders(refresh: true);
    _scrollController.addListener(_scrollListener);
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        _loadTenders(refresh: true);
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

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

  Future<void> _loadTenders({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _errorMessage = null;
      setState(() {
        _isLoading = true;
      });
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

      if (!mounted) return;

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
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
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
    final searched = _tenders.where((tender) {
      return tender.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (tender.companyName ?? '')
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          tender.location.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (_selectedSector == 'all') return searched;
    return searched
        .where((tender) => _detectSectorKey(tender) == _selectedSector)
        .toList();
  }

  Future<void> _navigateToTenderDetails(int tenderId) async {
    await context.push('/provider/tenders/$tenderId');
    if (mounted) {
      await _loadTenders(refresh: true);
    }
  }

  Future<void> _navigateToSubmitBid(int tenderId) async {
    await context.push('/provider/tenders/$tenderId/submit-bid');
    if (mounted) {
      await _loadTenders(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.availableTenders(context),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: () => _loadTenders(refresh: true),
            tooltip: AppStrings.refresh(context),
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: _buildBody(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return LoadingScreen(message: AppStrings.loading(context));
    }

    if (_errorMessage != null && _tenders.isEmpty) {
      return EmptyState(
        icon: Icons.error_outline,
        title: AppStrings.errorOccurred(context),
        subtitle: _errorMessage ?? '',
        actionText: AppStrings.retry(context),
        onAction: () => _loadTenders(refresh: true),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: DashboardSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: AppStrings.searchTenders(context),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.lightGray),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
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
                          },
                          selectedColor:
                              AppColors.primary.withValues(alpha: 0.2),
                          backgroundColor:
                              AppColors.background.withValues(alpha: 0.7),
                          labelStyle: TextStyle(
                            color:
                                isSelected ? AppColors.primary : AppColors.gray,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _loadTenders(refresh: true),
            color: AppColors.primary,
            child: _filteredTenders.isEmpty
                ? EmptyState(
                    icon: Icons.assignment_outlined,
                    title: _searchQuery.isNotEmpty
                        ? AppStrings.noSearchResults(context)
                        : AppStrings.noTendersAvailable(context),
                    subtitle: _searchQuery.isNotEmpty
                        ? AppStrings.noSearchResults(context)
                        : AppStrings.noOpenTenders(context),
                    actionText: AppStrings.refresh(context),
                    onAction: () => _loadTenders(refresh: true),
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
    );
  }

  Widget _buildTenderCard(TenderModel tender) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _navigateToTenderDetails(tender.id),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tender.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppStrings.company(context)}: ${tender.companyName ?? AppStrings.unknown(context)}',
                          style: const TextStyle(color: AppColors.gray),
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
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tender.formattedBudget,
                      style: const TextStyle(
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
                style: const TextStyle(color: AppColors.darkGray),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on,
                      size: 16, color: AppColors.gray),
                  const SizedBox(width: 4),
                  Text(tender.location),
                  const Spacer(),
                  const Icon(Icons.calendar_today,
                      size: 16, color: AppColors.gray),
                  const SizedBox(width: 4),
                  Text(AppStrings.daysLeftFormat(context, tender.daysLeft)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _navigateToTenderDetails(tender.id),
                      child: Text(AppStrings.details(context)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _navigateToSubmitBid(tender.id),
                      child: Text(AppStrings.submitBid(context)),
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

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _isLoadingMore
            ? const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: () => _loadTenders(),
                child: Text(AppStrings.loadMore(context)),
              ),
      ),
    );
  }
}
