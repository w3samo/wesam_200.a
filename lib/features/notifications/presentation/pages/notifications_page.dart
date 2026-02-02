// lib/features/notifications/presentation/pages/notifications_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/notification_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/models/notification_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _notificationService = NotificationService();
  final Storage _storage = Storage();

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

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications({bool refresh = false}) async {
    if (!mounted) return;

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
      final response = await _notificationService.getMyNotifications(
        page: _currentPage,
        perPage: 20,
      );

      print('📊 استجابة جلب الإشعارات: ${jsonEncode(response)}');

      if (!mounted) return;

      if (response['success'] == true) {
        final notifications = response['notifications'] as List<NotificationModel>;
        final total = response['total'] as int;
        final unread = response['unread_count'] as int;

        print('✅ تم جلب ${notifications.length} إشعار، غير مقروء: $unread');

        setState(() {
          if (refresh) {
            _notifications = notifications;
          } else {
            _notifications.addAll(notifications);
          }

          _totalNotifications = total;
          _unreadCount = unread;
          _hasMore = notifications.length >= 20;
          if (notifications.isNotEmpty) {
            _currentPage++;
          }

          _isLoading = false;
          _isLoadingMore = false;

          // تطبيق الفلاتر
          _applyFilters();
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'فشل في تحميل الإشعارات';
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      print('❌ خطأ في تحميل الإشعارات: $e');

      if (mounted) {
        setState(() {
          _errorMessage = 'خطأ في الاتصال: $e';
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
          final index = _notifications.indexWhere((n) => n.id == notificationId);
          if (index != -1) {
            _notifications[index] = _notifications[index].copyWith(isRead: true);
            _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
          }
          _applyFilters();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تعليم الإشعار كمقروء'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: ${result['message']}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      print('❌ خطأ في تعليم الإشعار كمقروء: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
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
          _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
          _unreadCount = 0;
          _applyFilters();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تعليم جميع الإشعارات كمقروءة'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: ${result['message']}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      print('❌ خطأ في تعليم جميع الإشعارات كمقروءة: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _deleteNotification(int notificationId) async {
    try {
      // هنا يمكنك إضافة دالة لحذف الإشعار إذا كان API يدعمها
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خاصية الحذف غير متاحة حالياً'),
          backgroundColor: AppColors.warning,
        ),
      );
    } catch (e) {
      print('❌ خطأ في حذف الإشعار: $e');
    }
  }

  Future<void> _clearAllNotifications() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف جميع الإشعارات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('خاصية الحذف غير متاحة حالياً'),
                  backgroundColor: AppColors.warning,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('حذف الكل'),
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
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'tender':
        return AppColors.primary;
      case 'bid':
        return AppColors.secondary;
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
        return Icons.request_quote;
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
        return 'مناقصة';
      case 'bid':
        return 'عرض';
      case 'payment':
        return 'دفع';
      case 'alert':
        return 'تنبيه';
      case 'reminder':
        return 'تذكير';
      case 'promotion':
        return 'ترويج';
      case 'system':
        return 'نظام';
      default:
        return 'عام';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'الإشعارات',
        showBackButton: true,
        actions: [
          // زر تعليم الكل كمقروء
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            onPressed: _markAllAsRead,
            tooltip: 'تعليم الكل كمقروء',
          ),
          // زر حذف الكل
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearAllNotifications,
            tooltip: 'حذف الكل',
          ),
        ],
      ),
      body: Column(
        children: [
          // فلاتر
          _buildFiltersSection(),

          // رسالة الخطأ
          if (_errorMessage != null)
            _buildErrorMessage(),

          // إحصائيات
          _buildStatsSection(),

          // قائمة الإشعارات
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredNotifications.isEmpty
                ? _buildEmptyState()
                : _buildNotificationsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // فلترة حالة القراءة
          Row(
            children: [
              const Text('الحالة:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('الكل'),
                    selected: _selectedFilter == 'all',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'all';
                        _applyFilters();
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('غير المقروء'),
                    selected: _selectedFilter == 'unread',
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = 'unread';
                        _applyFilters();
                      });
                    },
                    backgroundColor: _selectedFilter == 'unread'
                        ? AppColors.primary.withOpacity(0.1)
                        : null,
                  ),
                  FilterChip(
                    label: const Text('المقروء'),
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

          const SizedBox(height: 12),

          // فلترة النوع
          Row(
            children: [
              const Text('النوع:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('الكل'),
                        selected: _selectedType == 'all',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'all';
                            _applyFilters();
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('مناقصات'),
                        selected: _selectedType == 'tender',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'tender';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'tender'
                            ? AppColors.primary.withOpacity(0.1)
                            : null,
                      ),
                      FilterChip(
                        label: const Text('عروض'),
                        selected: _selectedType == 'bid',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'bid';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'bid'
                            ? AppColors.secondary.withOpacity(0.1)
                            : null,
                      ),
                      FilterChip(
                        label: const Text('دفعات'),
                        selected: _selectedType == 'payment',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'payment';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'payment'
                            ? AppColors.success.withOpacity(0.1)
                            : null,
                      ),
                      FilterChip(
                        label: const Text('نظام'),
                        selected: _selectedType == 'system',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'system';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'system'
                            ? AppColors.info.withOpacity(0.1)
                            : null,
                      ),
                      FilterChip(
                        label: const Text('تنبيهات'),
                        selected: _selectedType == 'alert',
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = 'alert';
                            _applyFilters();
                          });
                        },
                        backgroundColor: _selectedType == 'alert'
                            ? AppColors.error.withOpacity(0.1)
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
      padding: const EdgeInsets.all(16),
      color: AppColors.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('الإجمالي', '$_totalNotifications'),
          _buildStatItem('غير مقروء', '$_unreadCount', color: AppColors.primary),
          _buildStatItem('مقروء', '${_totalNotifications - _unreadCount}', color: AppColors.success),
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
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.gray,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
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
            onPressed: () => _loadNotifications(refresh: true),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off,
            size: 80,
            color: AppColors.gray.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد إشعارات',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'unread'
                ? 'لا توجد إشعارات غير مقروءة'
                : _selectedFilter == 'read'
                ? 'لا توجد إشعارات مقروءة'
                : 'سوف تظهر إشعاراتك هنا',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _loadNotifications(refresh: true),
            icon: const Icon(Icons.refresh),
            label: const Text('تحديث'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    return RefreshIndicator(
      onRefresh: () => _loadNotifications(refresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredNotifications.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _filteredNotifications.length) {
            return _buildLoadMoreButton();
          }

          final notification = _filteredNotifications[index];
          return _buildNotificationCard(notification);
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: notification.isRead ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: notification.isRead
              ? Colors.transparent
              : _getNotificationColor(notification.type).withOpacity(0.3),
          width: notification.isRead ? 0 : 2,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getNotificationColor(notification.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: _getNotificationColor(notification.type).withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: _getNotificationColor(notification.type),
            size: 24,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.title,
                style: TextStyle(
                  fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                  fontSize: 16,
                  color: notification.isRead ? AppColors.gray : Colors.black87,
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
                color: notification.isRead ? AppColors.gray : AppColors.darkGray,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getNotificationColor(notification.type).withOpacity(0.1),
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
                  style: TextStyle(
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
              child: const Row(
                children: [
                  Icon(Icons.mark_email_read, size: 20),
                  SizedBox(width: 8),
                  Text('تعليم كمقروء'),
                ],
              ),
              onTap: () => _markAsRead(notification.id),
            ),
            PopupMenuItem(
              child: const Row(
                children: [
                  Icon(Icons.delete, size: 20, color: AppColors.error),
                  SizedBox(width: 8),
                  Text('حذف', style: TextStyle(color: AppColors.error)),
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

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _isLoadingMore
            ? const CircularProgressIndicator()
            : ElevatedButton(
          onPressed: () => _loadNotifications(),
          child: const Text('تحميل المزيد'),
        ),
      ),
    );
  }
}