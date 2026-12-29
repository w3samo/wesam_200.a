import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/core/services/notification_service.dart';
import 'package:tenders_platform/shared/models/notification_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _notificationService = NotificationService();

  List<NotificationModel> _notifications = [];
  List<NotificationModel> _filteredNotifications = [];

  // حالة التحميل
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _totalNotifications = 0;
  int _unreadCount = 0;
  String? _errorMessage;

  // الفلاتر
  String _selectedFilter = 'all'; // all, unread, read
  String _selectedType = 'all'; // all, tender, bid, payment, system, alert

  // التحديث التلقائي
  Timer? _refreshTimer;
  final ValueNotifier<int> _unreadCountNotifier = ValueNotifier(0);
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _startAutoRefresh();
    _setupScrollListener();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _unreadCountNotifier.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    // تحديث كل 30 ثانية
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _loadNotifications(refresh: true);
      }
    });
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_isLoadingMore &&
          _hasMore) {
        _loadMoreNotifications();
      }
    });
  }

  Future<void> _loadMoreNotifications() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _notificationService.getMyNotifications(
        page: _currentPage + 1,
        perPage: 20,
      );

      if (response['success'] == true) {
        final notifications =
            response['notifications'] as List<NotificationModel>;

        setState(() {
          _notifications.addAll(notifications);
          _currentPage++;
          _hasMore = notifications.length >= 20;
          _applyFilters();
        });
      }
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadNotifications({bool refresh = false}) async {
    if (!mounted) return;

    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _errorMessage = null;
    }

    if (!refresh) {
      setState(() {
        _isLoadingMore = true;
      });
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final response = await _notificationService.getMyNotifications(
        page: 1,
        perPage: 20,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final notifications =
            response['notifications'] as List<NotificationModel>;
        final total = response['total'] as int;
        final unread = response['unread_count'] as int;

        setState(() {
          _notifications = notifications;
          _totalNotifications = total;
          _unreadCount = unread;
          _unreadCountNotifier.value = unread;
          _hasMore = notifications.length >= 20;
          _isLoading = false;
          _isLoadingMore = false;
          _applyFilters();
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ??
              AppStrings.notificationsLoadFailed(context); // ✅
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '${AppStrings.connectionError(context)}: $e'; // ✅
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  void _applyFilters() {
    List<NotificationModel> filtered = _notifications;

    // فلترة حسب حالة القراءة
    if (_selectedFilter == 'unread') {
      filtered = filtered.where((n) => !n.isRead).toList();
    } else if (_selectedFilter == 'read') {
      filtered = filtered.where((n) => n.isRead).toList();
    }

    // فلترة حسب النوع
    if (_selectedType != 'all') {
      filtered = filtered.where((n) => n.type == _selectedType).toList();
    }

    setState(() {
      _filteredNotifications = filtered;
    });
  }

  Future<void> _markAsRead(int notificationId) async {
    try {
      final result = await _notificationService.markAsRead(notificationId);

      if (result['success'] == true) {
        // تحديث الحالة محلياً
        setState(() {
          final index =
              _notifications.indexWhere((n) => n.id == notificationId);
          if (index != -1) {
            _notifications[index] =
                _notifications[index].copyWith(isRead: true);
            _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
            _unreadCountNotifier.value = _unreadCount;
          }
          _applyFilters();
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.notificationMarkedRead(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('${AppStrings.error(context)}: ${result['message']}'), // ✅
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error(context)}: $e'), // ✅
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final result = await _notificationService.markAllAsRead();

      if (result['success'] == true) {
        // تحديث جميع الإشعارات محلياً
        setState(() {
          _notifications =
              _notifications.map((n) => n.copyWith(isRead: true)).toList();
          _unreadCount = 0;
          _unreadCountNotifier.value = 0;
          _applyFilters();
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.allNotificationsRead(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('${AppStrings.error(context)}: ${result['message']}'), // ✅
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error(context)}: $e'), // ✅
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _deleteNotification(int notificationId) async {
    try {
      final success =
          await _notificationService.deleteNotification(notificationId);

      if (success) {
        // ✅ طريقة 1: إزالة الإشعار من القائمة مباشرة
        setState(() {
          _notifications.removeWhere((n) => n.id == notificationId);
        });

        // ✅ طريقة 2: إعادة تحميل الإشعارات من API (أنظف)
        await _loadNotifications();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.notificationDeleted(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        if (!mounted) return;
        throw Exception(AppStrings.deleteFailed(context)); // ✅
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.notificationDeleteFailed(context)), // ✅
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _clearAllNotifications() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.confirmDeleteAll(context)), // ✅
        content: Text(AppStrings.confirmDeleteAllMessage(context)), // ✅
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // إغلاق الـ Dialog

              try {
                final success =
                    await _notificationService.clearAllNotifications();

                if (success) {
                  setState(() {
                    _notifications.clear();
                  });

                  if (!context.mounted) return;
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          AppStrings.allNotificationsDeleted(context)), // ✅
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  if (!context.mounted) return;
                  if (!context.mounted) return;
                  throw Exception(AppStrings.deleteFailed(context)); // ✅
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.deleteAllFailed(context)), // ✅
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(AppStrings.deleteAll(context)), // ✅
          ),
        ],
      ),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // تعليم كمقروء إذا لم يكن مقروءاً
    if (!notification.isRead) {
      _markAsRead(notification.id);
    }

    // التنقل حسب نوع الإشعار
    if (notification.tenderId != null) {
      context.push('/provider/tenders/${notification.tenderId}');
    } else if (notification.bidId != null) {
      context.push('/provider/bids/${notification.bidId}');
    } else if (notification.paymentId != null) {
      context.push('/provider/financial');
    }

    // التعامل مع الأنواع الجديدة
    switch (notification.type) {
      case 'bid_submitted':
        if (notification.tenderId != null) {
          context.push('/company/tenders/${notification.tenderId}/bids');
        }
        break;
      case 'bid_won':
        if (notification.tenderId != null) {
          context.push('/provider/tenders/${notification.tenderId}');
        }
        break;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'tender':
        return AppColors.primary;
      case 'bid':
        return AppColors.secondary;
      case 'bid_submitted':
        return AppColors.info;
      case 'bid_won':
        return AppColors.success;
      case 'payment':
        return AppColors.success;
      case 'alert':
        return AppColors.error;
      case 'reminder':
        return AppColors.warning;
      case 'promotion':
        return AppColors.info;
      case 'system':
        return AppColors.gray;
      default:
        return AppColors.primary;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'tender':
        return Icons.description;
      case 'bid':
      case 'bid_submitted':
        return Icons.request_quote;
      case 'bid_won':
        return Icons.emoji_events;
      case 'payment':
        return Icons.attach_money;
      case 'alert':
        return Icons.warning;
      case 'reminder':
        return Icons.notifications_active;
      case 'promotion':
        return Icons.local_offer;
      case 'system':
        return Icons.settings;
      default:
        return Icons.notifications;
    }
  }

  String _getNotificationTypeText(String type) {
    switch (type) {
      case 'tender':
        return AppStrings.tender(context); // ✅
      case 'bid':
        return AppStrings.bid(context); // ✅
      case 'bid_submitted':
        return AppStrings.newBid(context); // ✅
      case 'bid_won':
        return AppStrings.bidWon(context); // ✅
      case 'payment':
        return AppStrings.payment(context); // ✅
      case 'alert':
        return AppStrings.alert(context); // ✅
      case 'reminder':
        return AppStrings.reminder(context); // ✅
      case 'promotion':
        return AppStrings.promotion(context); // ✅
      case 'system':
        return AppStrings.system(context); // ✅
      default:
        return AppStrings.general(context); // ✅
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.notifications(context), // ✅
        showBackButton: true,
        actions: [
          // زر تحديث العد
          ValueListenableBuilder<int>(
            valueListenable: _unreadCountNotifier,
            builder: (context, count, child) {
              if (count > 0) {
                return Badge(
                  label: Text('$count'),
                  child: IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () => _loadNotifications(refresh: true),
                    tooltip: AppStrings.refreshNotifications(context), // ✅
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () => _loadNotifications(refresh: true),
                tooltip: AppStrings.refreshNotifications(context), // ✅
              );
            },
          ),
          // زر تعليم الكل كمقروء
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            onPressed: _markAllAsRead,
            tooltip: AppStrings.markAllAsRead(context), // ✅
          ),
          // زر حذف الكل
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearAllNotifications,
            tooltip: AppStrings.deleteAll(context), // ✅
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                children: [
                  // فلاتر
                  _buildFiltersSection(),

                  // رسالة الخطأ
                  if (_errorMessage != null) _buildErrorMessage(),

                  // إحصائيات
                  _buildStatsSection(),

                  // قائمة الإشعارات
                  Expanded(
                    child: _isLoading
                        ? LoadingScreen(message: AppStrings.loading(context))
                        : _filteredNotifications.isEmpty
                            ? _buildEmptyState()
                            : _buildNotificationsList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Column(
        children: [
          // فلترة حالة القراءة
          Row(
            children: [
              Text(
                AppStrings.status(context), // ✅
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: Text(AppStrings.all(context)), // ✅
                    selected: _selectedFilter == 'all',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'all';
                        _applyFilters();
                      });
                    },
                  ),
                  FilterChip(
                    label: Text(AppStrings.unread(context)), // ✅
                    selected: _selectedFilter == 'unread',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'unread';
                        _applyFilters();
                      });
                    },
                    backgroundColor: _selectedFilter == 'unread'
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : null,
                  ),
                  FilterChip(
                    label: Text(AppStrings.read(context)), // ✅
                    selected: _selectedFilter == 'read',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'read';
                        _applyFilters();
                      });
                    },
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 8),

          // فلترة النوع
          Row(
            children: [
              Text(
                AppStrings.type(context), // ✅
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: Text(AppStrings.all(context)), // ✅
                        selected: _selectedType == 'all',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'all';
                            _applyFilters();
                          });
                        },
                      ),
                      FilterChip(
                        label: Text(AppStrings.tenders(context)), // ✅
                        selected: _selectedType == 'tender',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'tender';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'tender'
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : null,
                      ),
                      FilterChip(
                        label: Text(AppStrings.bids(context)), // ✅
                        selected: _selectedType == 'bid',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'bid';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'bid'
                            ? AppColors.secondary.withValues(alpha: 0.1)
                            : null,
                      ),
                      FilterChip(
                        label: Text(AppStrings.newBids(context)), // ✅
                        selected: _selectedType == 'bid_submitted',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'bid_submitted';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'bid_submitted'
                            ? AppColors.info.withValues(alpha: 0.1)
                            : null,
                      ),
                      FilterChip(
                        label: Text(AppStrings.bidWon(context)), // ✅
                        selected: _selectedType == 'bid_won',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'bid_won';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'bid_won'
                            ? AppColors.success.withValues(alpha: 0.1)
                            : null,
                      ),
                      FilterChip(
                        label: Text(AppStrings.payments(context)), // ✅
                        selected: _selectedType == 'payment',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'payment';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'payment'
                            ? AppColors.success.withValues(alpha: 0.1)
                            : null,
                      ),
                      FilterChip(
                        label: Text(AppStrings.system(context)), // ✅
                        selected: _selectedType == 'system',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'system';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'system'
                            ? AppColors.info.withValues(alpha: 0.1)
                            : null,
                      ),
                      FilterChip(
                        label: Text(AppStrings.alerts(context)), // ✅
                        selected: _selectedType == 'alert',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'alert';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'alert'
                            ? AppColors.error.withValues(alpha: 0.1)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppColors.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
              AppStrings.total(context), '$_totalNotifications'), // ✅
          _buildStatItem(AppStrings.unread(context), '$_unreadCount',
              color: AppColors.primary), // ✅
          _buildStatItem(
              AppStrings.read(context), '${_totalNotifications - _unreadCount}',
              color: AppColors.success), // ✅
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value, {Color? color}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.gray,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.errorOccurred(context), // ✅
                  style: const TextStyle(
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
            onPressed: () => _loadNotifications(refresh: true),
            child: Text(AppStrings.retry(context)), // ✅
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final subtitle = _selectedFilter == 'unread'
        ? AppStrings.noUnreadNotifications(context)
        : _selectedFilter == 'read'
            ? AppStrings.noReadNotifications(context)
            : _selectedType != 'all'
                ? '${AppStrings.noNotificationsOfType(context)} ${_getNotificationTypeText(_selectedType)}'
                : AppStrings.notificationsWillAppearHere(context);

    return EmptyState(
      icon: Icons.notifications_off_outlined,
      title: AppStrings.noNotifications(context),
      subtitle: subtitle,
      actionText: AppStrings.refresh(context),
      onAction: () => _loadNotifications(refresh: true),
    );
  }

  Widget _buildNotificationsList() {
    return RefreshIndicator(
      onRefresh: () => _loadNotifications(refresh: true),
      color: AppColors.primary,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _filteredNotifications.length +
            (_isLoadingMore ? 1 : 0) +
            (_hasMore && !_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _filteredNotifications.length) {
            if (_isLoadingMore) {
              return _buildLoadingIndicator();
            }
            if (_hasMore) {
              return _buildLoadMoreButton();
            }
            return const SizedBox();
          }

          final notification = _filteredNotifications[index];
          return _buildNotificationCard(notification);
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    final isNewNotification = notification.type == 'bid_submitted' ||
        notification.type == 'bid_won' ||
        !notification.isRead;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isNewNotification ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isNewNotification
              ? _getNotificationColor(notification.type).withValues(alpha: 0.3)
              : Colors.transparent,
          width: isNewNotification ? 2 : 0,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color:
                _getNotificationColor(notification.type).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: _getNotificationColor(notification.type)
                  .withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: _getNotificationColor(notification.type),
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.title,
                style: TextStyle(
                  fontWeight:
                      isNewNotification ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                  color: isNewNotification ? Colors.black87 : AppColors.gray,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.message,
              style: TextStyle(
                color: isNewNotification ? AppColors.darkGray : AppColors.gray,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getNotificationColor(notification.type)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getNotificationTypeText(notification.type),
                    style: TextStyle(
                      color: _getNotificationColor(notification.type),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  notification.formattedTime,
                  style: const TextStyle(
                    color: AppColors.gray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Row(
                children: [
                  const Icon(Icons.mark_email_read, size: 20),
                  const SizedBox(width: 8),
                  Text(AppStrings.markAsRead(context)), // ✅
                ],
              ),
              onTap: () => _markAsRead(notification.id),
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  const Icon(Icons.delete, size: 20, color: AppColors.error),
                  const SizedBox(width: 8),
                  Text(AppStrings.delete(context),
                      style: const TextStyle(color: AppColors.error)), // ✅
                ],
              ),
              onTap: () => _deleteNotification(notification.id),
            ),
          ],
        ),
        onTap: () => _handleNotificationTap(notification),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ElevatedButton(
          onPressed: _loadMoreNotifications,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.expand_more),
              const SizedBox(width: 8),
              Text(AppStrings.loadMore(context)), // ✅
            ],
          ),
        ),
      ),
    );
  }
}
