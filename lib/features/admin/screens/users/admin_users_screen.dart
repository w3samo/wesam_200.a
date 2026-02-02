// lib/features/admin/screens/users/admin_users_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/admin_users_viewmodel.dart';
import '../../models/user_model.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late AdminUsersViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = AdminUsersViewModel();
    _viewModel.loadUsers();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _viewModel.loadUsers();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminUsersViewModel>.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة المستخدمين'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
            ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<AdminUsersViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading && viewModel.users.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.errorMessage != null && viewModel.users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(viewModel.errorMessage!),
                ElevatedButton(
                  onPressed: () => viewModel.loadUsers(refresh: true),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'بحث',
                  labelText: 'بحث عن مستخدم',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            // Users List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await viewModel.loadUsers(refresh: true);
                },
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: viewModel.users.length + 1,
                  itemBuilder: (context, index) {
                    if (index == viewModel.users.length) {
                      if (viewModel.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (!viewModel.hasMore) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              'لا توجد المزيد من المستخدمين',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        );
                      }
                      return Container();
                    }

                    final user = viewModel.users[index];
                    return _buildUserCard(user, context, viewModel);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUserCard(AdminUser user, BuildContext context, AdminUsersViewModel viewModel) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getUserColor(user.type),
          child: Text(
            user.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Text(user.type == 'company'
                ? user.companyName ?? 'شركة'
                : user.businessName ?? 'مزود'),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: user.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    user.statusText,
                    style: TextStyle(
                      color: user.statusColor,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (!user.isVerified)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'غير موثق',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            // إضافة إحصائيات سريعة
            if (user.tenderCount > 0 || user.bidCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Row(
                  children: [
                    if (user.tenderCount > 0)
                      Row(
                        children: [
                          const Icon(Icons.description, size: 12, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text('${user.tenderCount} مناقصة', style: const TextStyle(fontSize: 11, color: Colors.blue)),
                        ],
                      ),
                    if (user.tenderCount > 0 && user.bidCount > 0) const SizedBox(width: 12),
                    if (user.bidCount > 0)
                      Row(
                        children: [
                          const Icon(Icons.gavel, size: 12, color: Colors.green),
                          const SizedBox(width: 4),
                          Text('${user.bidCount} عرض', style: const TextStyle(fontSize: 11, color: Colors.green)),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showUserActions(user, context, viewModel),
        ),
        onTap: () => _showUserDetails(user, context, viewModel),
      ),
    );
  }

  Color _getUserColor(String type) {
    switch (type) {
      case 'admin': return Colors.purple;
      case 'company': return Colors.blue;
      case 'provider': return Colors.green;
      default: return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تصفية المستخدمين'),
          content: const Text('اختر نوع التصفية...'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _viewModel.applyFilter(UserFilter(userType: UserType.company));
              },
              child: const Text('شركات فقط'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _viewModel.applyFilter(UserFilter(userType: UserType.provider));
              },
              child: const Text('مزودين فقط'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _viewModel.clearFilter();
              },
              child: const Text('إلغاء التصفية'),
            ),
          ],
        );
      },
    );
  }

  void _showUserActions(AdminUser user, BuildContext context, AdminUsersViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.remove_red_eye),
                title: const Text('عرض التفاصيل'),
                onTap: () {
                  Navigator.pop(context);
                  _showUserDetails(user, context, viewModel);
                },
              ),
              if (user.status == UserStatus.pending)
                ListTile(
                  leading: const Icon(Icons.verified, color: Colors.green),
                  title: const Text('تفعيل الحساب'),
                  onTap: () {
                    Navigator.pop(context);
                    _updateUserStatus(user, 'active', context, viewModel);
                  },
                ),
              if (user.status == UserStatus.active)
                ListTile(
                  leading: const Icon(Icons.block, color: Colors.red),
                  title: const Text('حظر المستخدم'),
                  onTap: () {
                    Navigator.pop(context);
                    _updateUserStatus(user, 'blocked', context, viewModel);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.mail),
                title: const Text('إرسال رسالة'),
                onTap: () {
                  Navigator.pop(context);
                  _sendMessage(user);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUserDetails(AdminUser user, BuildContext context, AdminUsersViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(user.name),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('البريد الإلكتروني:', user.email),
                _buildDetailRow('رقم الهاتف:', user.phone),
                _buildDetailRow('نوع الحساب:', user.type),
                if (user.companyName != null)
                  _buildDetailRow('اسم الشركة:', user.companyName!),
                if (user.businessName != null)
                  _buildDetailRow('اسم النشاط:', user.businessName!),
                _buildDetailRow('حالة الحساب:', user.statusText),
                _buildDetailRow('تاريخ التسجيل:',
                    '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'),
                if (user.rating != null)
                  _buildDetailRow('التقييم:', user.rating!.toStringAsFixed(1)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _updateUserStatus(
      AdminUser user,
      String status,
      BuildContext context,
      AdminUsersViewModel viewModel,
      ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController notesController = TextEditingController();
        return AlertDialog(
          title: Text(
            status == 'active' ? 'تفعيل الحساب' : 'حظر الحساب',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('هل أنت متأكد من هذا الإجراء؟'),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  hintText: 'ملاحظات (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, notesController.text),
              child: Text(status == 'active' ? 'تفعيل' : 'حظر'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      await viewModel.updateUserStatus(
        userId: user.id,
        status: status,
        notes: result,
      );
    }
  }

  void _sendMessage(AdminUser user) {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController messageController = TextEditingController();
        return AlertDialog(
          title: Text('إرسال رسالة إلى ${user.name}'),
          content: TextField(
            controller: messageController,
            decoration: const InputDecoration(
              hintText: 'اكتب رسالتك هنا...',
              border: OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إرسال الرسالة')),
                );
              },
              child: const Text('إرسال'),
            ),
          ],
        );
      },
    );
  }
}