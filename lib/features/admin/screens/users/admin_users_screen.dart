import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/utils/storage.dart';
import '../../viewmodels/admin_users_viewmodel.dart';
import '../../models/user_model.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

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
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(AppStrings.manageUsers(context)), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
              tooltip: AppStrings.filter(context), // âœ…
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmLogout(context),
              tooltip: AppStrings.logout(context), // âœ…
            ),
          ],
        ),
        body: DashboardPageBackground(
          maxWidth: 1200,
          child: _buildBody(),
        ),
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
                  child: Text(AppStrings.retry(context)), // âœ…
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
                decoration: InputDecoration(
                  hintText: AppStrings.search(context), // âœ…
                  labelText: AppStrings.searchForUser(context), // âœ…
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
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
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              AppStrings.noMoreUsers(context), // âœ…
                              style: const TextStyle(color: Colors.grey),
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

  void _confirmLogout(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.confirmLogout(context)), // âœ…
        content: Text(AppStrings.confirmLogoutMessage(context)), // âœ…
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel(context)), // âœ…
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Storage().clearAll();
              if (!parentContext.mounted) return;
              parentContext.go('/login');
            },
            child: Text(
              AppStrings.logout(context), // âœ…
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(
      AdminUser user, BuildContext context, AdminUsersViewModel viewModel) {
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
                ? user.companyName ?? AppStrings.company(context) // âœ…
                : user.businessName ?? AppStrings.provider(context)), // âœ…
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: user.statusColor.withValues(alpha: 0.1),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      AppStrings.unverified(context), // âœ…
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            // ط¥ط¶ط§ظپط© ط¥ط­طµط§ط¦ظٹط§طھ ط³ط±ظٹط¹ط©
            if (user.tenderCount > 0 || user.bidCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Row(
                  children: [
                    if (user.tenderCount > 0)
                      Row(
                        children: [
                          const Icon(Icons.description,
                              size: 12, color: Color(0xFF0F5392)),
                          const SizedBox(width: 4),
                          Text(
                              '${user.tenderCount} ${AppStrings.tenders(context)}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF0F5392))), // âœ…
                        ],
                      ),
                    if (user.tenderCount > 0 && user.bidCount > 0)
                      const SizedBox(width: 12),
                    if (user.bidCount > 0)
                      Row(
                        children: [
                          const Icon(Icons.gavel,
                              size: 12, color: Colors.green),
                          const SizedBox(width: 4),
                          Text('${user.bidCount} ${AppStrings.bids(context)}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.green)), // âœ…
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
      case 'admin':
        return AppColors.primary;
      case 'company':
        return const Color(0xFF0F5392);
      case 'provider':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppStrings.filterUsers(context)), // âœ…
          content: Text(AppStrings.selectFilterType(context)), // âœ…
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _viewModel.applyFilter(UserFilter(userType: UserType.company));
              },
              child: Text(AppStrings.companiesOnly(context)), // âœ…
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _viewModel.applyFilter(UserFilter(userType: UserType.provider));
              },
              child: Text(AppStrings.providersOnly(context)), // âœ…
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _viewModel.clearFilter();
              },
              child: Text(AppStrings.clearFilter(context)), // âœ…
            ),
          ],
        );
      },
    );
  }

  void _showUserActions(
      AdminUser user, BuildContext context, AdminUsersViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.remove_red_eye),
                title: Text(AppStrings.viewDetails(context)), // âœ…
                onTap: () {
                  Navigator.pop(context);
                  _showUserDetails(user, context, viewModel);
                },
              ),
              if (user.status == UserStatus.pending)
                ListTile(
                  leading: const Icon(Icons.verified, color: Colors.green),
                  title: Text(AppStrings.activateAccount(context)), // âœ…
                  onTap: () {
                    Navigator.pop(context);
                    _updateUserStatus(user, 'active', context, viewModel);
                  },
                ),
              if (user.status == UserStatus.active)
                ListTile(
                  leading: const Icon(Icons.block, color: Colors.red),
                  title: Text(AppStrings.blockUser(context)), // âœ…
                  onTap: () {
                    Navigator.pop(context);
                    _updateUserStatus(user, 'blocked', context, viewModel);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.mail),
                title: Text(AppStrings.sendMessage(context)), // âœ…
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

  void _showUserDetails(
      AdminUser user, BuildContext context, AdminUsersViewModel viewModel) {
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
                _buildDetailRow(AppStrings.email(context), user.email), // âœ…
                _buildDetailRow(
                    AppStrings.phoneNumber(context), user.phone), // âœ…
                _buildDetailRow(
                    AppStrings.accountType(context), user.type), // âœ…
                if (user.companyName != null)
                  _buildDetailRow(AppStrings.companyName(context),
                      user.companyName!), // âœ…
                if (user.businessName != null)
                  _buildDetailRow(AppStrings.businessName(context),
                      user.businessName!), // âœ…
                _buildDetailRow(
                    AppStrings.accountStatus(context), user.statusText), // âœ…
                _buildDetailRow(AppStrings.registrationDate(context),
                    '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'), // âœ…
                if (user.rating != null)
                  _buildDetailRow(AppStrings.rating(context),
                      user.rating!.toStringAsFixed(1)), // âœ…
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.close(context)), // âœ…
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
            status == 'active'
                ? AppStrings.activateAccount(context)
                : AppStrings.blockUser(context), // âœ…
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppStrings.confirmAction(context)), // âœ…
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  hintText: AppStrings.notesOptional(context), // âœ…
                  border: const OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, notesController.text),
              child: Text(status == 'active'
                  ? AppStrings.activate(context)
                  : AppStrings.block(context)), // âœ…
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
          title:
              Text('${AppStrings.sendMessageTo(context)} ${user.name}'), // âœ…
          content: TextField(
            controller: messageController,
            decoration: InputDecoration(
              hintText: AppStrings.typeYourMessageHere(context), // âœ…
              border: const OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(AppStrings.messageSent(context))), // âœ…
                );
              },
              child: Text(AppStrings.send(context)), // âœ…
            ),
          ],
        );
      },
    );
  }
}
