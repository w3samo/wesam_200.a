import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/features/tenders/data/tender_repository.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/services/tender_service.dart';

class CompanyTendersPage extends StatefulWidget {
  const CompanyTendersPage({super.key});

  @override
  State<CompanyTendersPage> createState() => _CompanyTendersPageState();
}

class _CompanyTendersPageState extends State<CompanyTendersPage> {
  final TenderRepository _tenderRepository = TenderRepository();
  Timer? _refreshTimer;

  List<TenderModel> _tenders = [];
  List<TenderModel> _filteredTenders = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedStatus = 'all';

  // تحديث قائمة الحالات:
  final List<String> _statusOptions = [
    'all',
    'open',
    'payment_pending',
    'payment_rejected',
    'under_review',
    'payment_confirmed',
    'in_progress',
    'completed',
    'closed',
    'draft',
  ];

  void _testAPI() async {
    try {
      // اختبر مع TenderRepository
      final repo = TenderRepository();
      final tenders = await repo.getMyTenders();

      // اختبر مع TenderService
      final service = TenderService();
      await service.getMyTenders();

      // طباعة بعض البيانات
      if (tenders.isNotEmpty) {}

      // جرب API مباشرة
      final apiClient = ApiClient();
      final response = await apiClient.get('/api/my-tenders');

      if (response.data['data'] != null) {
        if (response.data['data'] is List) {
        } else if (response.data['data'] is Map) {
          if (response.data['data']['data'] is List) {}
        }
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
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

    // اختبار API بعد تحميل الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testAPI();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _navigateToTenderBids(int tenderId) async {
    await context.push('/company/tenders/$tenderId/bids');
    if (mounted) {
      await _refreshData();
    }
  }

  Future<void> _navigateToManageAttachments(
      int tenderId, String tenderTitle) async {
    await context.push('/company/tenders/$tenderId/attachments', extra: {
      'tenderId': tenderId,
      'tenderTitle': tenderTitle,
    });
    if (mounted) {
      await _refreshData();
    }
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

    // تطبيق فلتر الحالة
    if (_selectedStatus != 'all') {
      filtered =
          filtered.where((tender) => tender.status == _selectedStatus).toList();
    }

    setState(() {
      _filteredTenders = filtered;
    });
  }

  Future<void> _navigateToCreateTender() async {
    final result = await context.push('/company/tenders/create');
    if (!mounted) return;

    if (result is TenderModel) {
      setState(() {
        _tenders.insert(0, result);
      });
      _filterTenders();
      return;
    }

    await _refreshData();
  }

  Future<void> _navigateToTenderDetails(TenderModel tender) async {
    await context.push('/company/tenders/${tender.id}');
    if (mounted) {
      await _refreshData();
    }
  }

  Future<void> _editTender(TenderModel tender) async {
    await context.push(
      '/company/tenders/${tender.id}/edit',
      extra: {'tender': tender},
    );
    if (mounted) {
      await _refreshData();
    }
  }

  Future<void> _deleteTender(TenderModel tender) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.confirmDelete(context)), // ✅
        content: Text(
            '${AppStrings.confirmDeleteTender(context)} "${tender.title}"؟'), // ✅
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(AppStrings.delete(context)), // ✅
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _tenderRepository.deleteTender(tender.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.tenderDeleted(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
        _loadTenders();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.deleteFailed(context)}: $e'), // ✅
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    await _loadTenders();
  }

  // دالة بدأ تنفيذ المناقصة
  Future<void> _startTenderExecution(int tenderId) async {
    try {
      final tenderService = TenderService();
      final result = await tenderService.startExecution(tenderId);

      if (result['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.executionStarted(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
        _refreshData();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                result['message'] ?? AppStrings.executionFailed(context)), // ✅
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorOccurred(context)}: $e'), // ✅
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final maxContentWidth = width >= 1400 ? 1240.0 : 1100.0;
    final useGridLayout = width >= 1100;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.myTenders(context),
        showBackButton: true,
        onBackPressed: () => context.pop(),
      ),
      body: DashboardPageBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: DashboardSurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        TextField(
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                            _filterTenders();
                          },
                          decoration: InputDecoration(
                            hintText: AppStrings.searchTenders(context),
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor:
                                AppColors.background.withValues(alpha: 0.75),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 46,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: _statusOptions.map((status) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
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
                                      _selectedStatus =
                                          selected ? status : 'all';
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
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _filteredTenders.isEmpty
                            ? EmptyState(
                                icon: Icons.assignment_outlined,
                                title: AppStrings.noTenders(context),
                                subtitle: _tenders.isEmpty
                                    ? AppStrings.createFirstTender(context)
                                    : AppStrings.noSearchResults(context),
                                actionText: _tenders.isEmpty
                                    ? AppStrings.createTender(context)
                                    : null,
                                onAction: _tenders.isEmpty
                                    ? _navigateToCreateTender
                                    : null,
                              )
                            : useGridLayout
                                ? GridView.builder(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: _filteredTenders.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      childAspectRatio: 1.05,
                                    ),
                                    itemBuilder: (context, index) {
                                      final tender = _filteredTenders[index];
                                      return _buildTenderCard(tender);
                                    },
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreateTender,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }

  Widget _buildTenderCard(TenderModel tender) {
    // تحديد الأزرار الإضافية بناءً على الحالة
    final bool showPaymentButton = tender.status == 'payment_pending' ||
        tender.status == 'payment_rejected';

    final bool showStartExecutionButton = tender.status == 'payment_confirmed';

    final bool showCloseButton = tender.status == 'in_progress';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _navigateToTenderDetails(tender),
        borderRadius: BorderRadius.circular(12),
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
                      color:
                          _getStatusColor(tender.status).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(tender.status),
                      style: TextStyle(
                        fontSize: 11,
                        color: _getStatusColor(tender.status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Text(
                tender.description.length > 100
                    ? '${tender.description.substring(0, 100)}...'
                    : tender.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.gray,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  _buildTenderInfo(
                    Icons.location_on_outlined,
                    tender.location,
                  ),
                  const SizedBox(width: 16),
                  _buildTenderInfo(
                    Icons.attach_money_outlined,
                    '${tender.budget.toStringAsFixed(0)} شيكل',
                  ),
                  const SizedBox(width: 16),
                  _buildTenderInfo(
                    Icons.calendar_today_outlined,
                    AppStrings.daysLeftFormat(context, tender.daysLeft), // ✅
                  ),
                ],
              ),

              // 🔥 قسم الأزرار الإضافية بناءً على الحالة
              if (showPaymentButton ||
                  showStartExecutionButton ||
                  showCloseButton) ...[
                const SizedBox(height: 12),

                // زر رفع إيصال الدفع
                if (showPaymentButton)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push(
                          '/company/tenders/${tender.id}/upload-proof',
                          extra: {'tenderTitle': tender.title},
                        );
                      },
                      icon: Icon(
                        tender.status == 'payment_rejected'
                            ? Icons.replay_outlined
                            : Icons.receipt_outlined,
                      ),
                      label: Text(
                        tender.status == 'payment_rejected'
                            ? AppStrings.uploadReceiptAgain(context) // ✅
                            : AppStrings.uploadReceipt(context), // ✅
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warning,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size(double.infinity, 44),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                // زر بدأ التنفيذ
                if (showStartExecutionButton) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _startTenderExecution(tender.id);
                      },
                      icon: const Icon(Icons.play_arrow_outlined),
                      label: Text(AppStrings.startExecution(context)), // ✅
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],

                // زر إغلاق المناقصة
                if (showCloseButton) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/company/tenders/${tender.id}/close');
                      },
                      icon: const Icon(Icons.task_alt_outlined),
                      label: Text(AppStrings.closeTender(context)), // ✅
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],

              // قسم الأزرار العادية
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // زر التفاصيل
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

                      // زر التعديل (أصفر)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _editTender(tender),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 40),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.edit, size: 16),
                              const SizedBox(width: 4),
                              Text(AppStrings.edit(context)), // ✅
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // زر الحذف (أحمر)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _deleteTender(tender),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 40),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.delete, size: 16),
                              const SizedBox(width: 4),
                              Text(AppStrings.delete(context)), // ✅
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // زر المرفقات - دائماً ظاهر
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          onPressed: () => _navigateToManageAttachments(
                              tender.id, tender.title),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                tender.attachments?.isNotEmpty == true
                                    ? AppColors.primary.withValues(alpha: 0.1)
                                    : AppColors.lightGray,
                          ),
                          icon: Icon(
                            Icons.attach_file,
                            size: 20,
                            color: tender.attachments?.isNotEmpty == true
                                ? AppColors.primary
                                : AppColors.gray,
                          ),
                          tooltip: AppStrings.manageAttachments(context), // ✅
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // زر العروض (يظهر فقط إذا كانت المناقصة نشطة ولها عروض)
                  if (tender.isActive &&
                      tender.bidsCount != null &&
                      tender.bidsCount! > 0)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _navigateToTenderBids(tender.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          minimumSize: const Size(0, 40),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.request_quote, size: 16),
                            const SizedBox(width: 4),
                            Text(AppStrings.bids(context)), // ✅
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
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  // تحديث دالة _getStatusColor:
  Color _getStatusColor(String status) {
    switch (status) {
      case 'payment_pending':
      case 'payment_rejected':
        return AppColors.warning;
      case 'under_review':
        return AppColors.info;
      case 'payment_confirmed':
        return Colors.orange;
      case 'open':
        return AppColors.success;
      case 'draft':
        return AppColors.gray;
      case 'in_progress':
        return AppColors.info;
      case 'completed':
        return AppColors.success;
      case 'closed':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  // تحديث دالة _getStatusText:
  String _getStatusText(String status) {
    switch (status) {
      case 'payment_pending':
        return AppStrings.paymentPending(context); // ✅
      case 'payment_rejected':
        return AppStrings.paymentRejected(context); // ✅
      case 'under_review':
        return AppStrings.underReview(context); // ✅
      case 'payment_confirmed':
        return AppStrings.paymentConfirmed(context); // ✅
      case 'open':
        return AppStrings.open(context); // ✅
      case 'in_progress':
        return AppStrings.inProgress(context); // ✅
      case 'draft':
        return AppStrings.draft(context); // ✅
      case 'completed':
        return AppStrings.completed(context); // ✅
      case 'closed':
        return AppStrings.closed(context); // ✅
      case 'all':
        return AppStrings.all(context); // ✅
      default:
        return status;
    }
  }
}
