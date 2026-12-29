import 'package:flutter/material.dart';
import 'package:tenders_platform/core/utils/open_url.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import '../../../../core/api/api_response.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class ContractsScreen extends StatefulWidget {
  const ContractsScreen({super.key});

  @override
  State<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends State<ContractsScreen> {
  late ContractsViewModel _viewModel;
  final Map<String, bool> _downloadingContracts = {};
  final Dio dioClient = Dio();

  @override
  void initState() {
    super.initState();
    _viewModel = ContractsViewModel();
    // âœ… ط§ط³طھط®ط¯ط§ظ… addPostFrameCallback ظ„ط¶ظ…ط§ظ† ظˆط¬ظˆط¯ context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadContracts(context);
    });
  }

  Future<void> _loadContracts(BuildContext context) async {
    await _viewModel.loadContracts(context);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(AppStrings.contracts(context)), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () =>
                  _loadContracts(context), // âœ… طھظ…ط±ظٹط± context
              tooltip: AppStrings.refresh(context), // âœ…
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
          child: Consumer<ContractsViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.isLoading) return const LoadingScreen();

              if (viewModel.errorMessage != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            _loadContracts(context), // âœ… طھظ…ط±ظٹط± context
                        child: Text(AppStrings.retry(context)), // âœ…
                      ),
                    ],
                  ),
                );
              }

              if (viewModel.contracts.isEmpty) {
                return EmptyState(
                  icon: Icons.description,
                  title: AppStrings.noContracts(context), // âœ…
                  subtitle: AppStrings.noContractsYet(context), // âœ…
                );
              }

              return RefreshIndicator(
                onRefresh: () async =>
                    await _loadContracts(context), // âœ… طھظ…ط±ظٹط± context
                child: ListView.builder(
                  itemCount: viewModel.contracts.length,
                  itemBuilder: (context, index) {
                    final contract = viewModel.contracts[index];
                    return _buildContractCard(contract);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContractCard(Map<String, dynamic> contract) {
    final tender = contract['tender'] ?? {};
    final company = contract['company'] ?? {};
    final provider = contract['provider'] ?? {};
    final bid = contract['bid_details'] ?? contract['financial_terms'] ?? {};

    final contractId =
        contract['tender_id']?.toString() ?? contract['id']?.toString();
    final isDownloading = _downloadingContracts[contractId] ?? false;

    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 2,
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
                    '${AppStrings.contract(context)} ${contract['contract_number'] ?? AppStrings.unknown(context)}', // âœ…
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(tender['status'] ?? 'open'),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(tender['status'] ?? 'open'),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildContractInfoRow(AppStrings.tender(context),
                tender['title'] ?? AppStrings.unknown(context)), // âœ…
            _buildContractInfoRow(AppStrings.company(context),
                company['name'] ?? AppStrings.unknown(context)), // âœ…
            _buildContractInfoRow(AppStrings.provider(context),
                provider['name'] ?? AppStrings.unknown(context)), // âœ…
            _buildContractInfoRow(AppStrings.amount(context),
                '${bid['amount'] ?? bid['total_amount'] ?? 0} شيكل'), // âœ…
            _buildContractInfoRow(
                AppStrings.date(context),
                contract['awarded_at'] ??
                    contract['created_at'] ??
                    AppStrings.unknown(context)), // âœ…
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (contractId != null) ...[
                  IconButton(
                    icon: const Icon(Icons.visibility, size: 20),
                    onPressed: () => _viewContractDetails(contract),
                    tooltip: AppStrings.viewDetails(context), // âœ…
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.download, size: 20),
                        onPressed: isDownloading
                            ? null
                            : () => _downloadContract(contract),
                        tooltip: AppStrings.downloadContract(context), // âœ…
                      ),
                      if (isDownloading)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 16,
                            height: 16,
                            padding: const EdgeInsets.all(2),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF0F5392)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContractInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'in_progress':
      case 'awarded':
        return const Color(0xFF0F5392);
      case 'completed':
        return Colors.green;
      case 'open':
        return Colors.orange;
      case 'pending':
        return Colors.amber;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'in_progress':
        return AppStrings.inProgress(context); // âœ…
      case 'awarded':
        return AppStrings.awarded(context); // âœ…
      case 'completed':
        return AppStrings.completed(context); // âœ…
      case 'open':
        return AppStrings.open(context); // âœ…
      case 'pending':
        return AppStrings.pending(context); // âœ…
      case 'cancelled':
        return AppStrings.cancelled(context); // âœ…
      default:
        return status;
    }
  }

  void _viewContractDetails(Map<String, dynamic> contract) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            '${AppStrings.contract(context)} ${contract['contract_number'] ?? AppStrings.unknown(context)}'), // âœ…
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(
                  AppStrings.contractNumber(context),
                  contract['contract_number'] ??
                      AppStrings.unknown(context)), // âœ…
              _buildDetailRow(
                  AppStrings.tender(context),
                  contract['tender']?['title'] ??
                      AppStrings.unknown(context)), // âœ…
              _buildDetailRow(
                  AppStrings.company(context),
                  contract['company']?['name'] ??
                      AppStrings.unknown(context)), // âœ…
              _buildDetailRow(
                  AppStrings.provider(context),
                  contract['provider']?['name'] ??
                      AppStrings.unknown(context)), // âœ…
              _buildDetailRow(AppStrings.amount(context),
                  '${contract['bid_details']?['amount'] ?? 0} شيكل'), // âœ…
              _buildDetailRow(AppStrings.date(context),
                  contract['awarded_at'] ?? AppStrings.unknown(context)), // âœ…
              _buildDetailRow(
                  AppStrings.status(context),
                  _getStatusText(
                      contract['tender']?['status'] ?? 'open')), // âœ…
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.close(context)), // âœ…
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _downloadContract(contract);
            },
            child: Text(AppStrings.downloadContract(context)), // âœ…
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _downloadContract(Map<String, dynamic> contract) async {
    final contractId =
        contract['tender_id']?.toString() ?? contract['id']?.toString();
    final contractNumber =
        contract['contract_number'] ?? AppStrings.unknown(context); // âœ…

    if (contractId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppStrings.cannotDetermineContractNumber(context)), // âœ…
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _downloadingContracts[contractId] = true;
    });

    try {
      // âœ… طھظ…ط±ظٹط± context ط¥ظ„ظ‰ getDownloadUrl
      final urlResponse = await _viewModel.getDownloadUrl(contractId, context);

      if (!urlResponse.success || urlResponse.data == null) {
        throw Exception(urlResponse.message); // âœ…
      }

      final responseData = urlResponse.data as Map<String, dynamic>;

      // ط§ظ„ط­ط§ظ„ط©: ط¹ط±ط¶ ظ†طµ ط§ظ„ط¹ظ‚ط¯ ظپظٹ dialog
      if (responseData['has_text'] == true &&
          responseData['contract_text'] != null) {
        final contractText = responseData['contract_text'] as String;

        await _showContractDialog(contractText, contractNumber, contractId);
        return;
      }

      // ط§ظ„ط­ط§ظ„ط©: ظپطھط­ ط±ط§ط¨ط· ط§ظ„طھط­ظ…ظٹظ„
      final downloadUrls =
          responseData['download_urls'] as Map<String, dynamic>?;
      if (downloadUrls != null && downloadUrls['text'] != null) {
        final downloadUrl = downloadUrls['text'] as String;

        if (kIsWeb) {
          await openUrl(downloadUrl);
        } else {
          if (!mounted) return;
          throw Exception(
              '${AppStrings.openLinkManually(context)}: $downloadUrl'); // âœ…
        }

        setState(() {
          _downloadingContracts[contractId] = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.contractDownloadLinkOpened(
                context, contractNumber)), // âœ…
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }

      if (!mounted) return;
      throw Exception(AppStrings.noDataAvailableForDownload(context)); // âœ…
    } catch (e) {
      setState(() {
        _downloadingContracts[contractId] = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.downloadError(context)}: $e'), // âœ…
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showContractDialog(
      String contractText, String contractNumber, String contractId) async {
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              children: [
                Text('${AppStrings.contract(context)} #$contractNumber'), // âœ…
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.content_copy),
                  onPressed: () async {
                    // ط§ط³طھط®ط¯ط§ظ… Clipboard ظ…ظ† context
                    final clipboardData = ClipboardData(text: contractText);
                    await Clipboard.setData(clipboardData);

                    if (!context.mounted) return;
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(AppStrings.contractTextCopied(context)), // âœ…
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  tooltip: AppStrings.copyText(context), // âœ…
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: SelectableText(
                  contractText,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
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
      ),
    );

    setState(() {
      _downloadingContracts[contractId] = false;
    });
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
}

// ==========================
// ViewModel ط§ظ„ط¹ظ‚ظˆط¯
// ==========================
class ContractsViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<Map<String, dynamic>> _contracts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get contracts => _contracts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _setContracts(List<Map<String, dynamic>> contracts) {
    _contracts = contracts;
    notifyListeners();
  }

  Future<void> loadContracts(BuildContext context) async {
    _setLoading(true);
    _setErrorMessage(null);

    try {
      final response = await _adminService.getContracts();

      if (response.success && response.data != null) {
        final rawList = response.data!;
        final List<Map<String, dynamic>> convertedContracts = [];

        for (var item in rawList) {
          if (item is Map<String, dynamic>) {
            convertedContracts.add(item);
          }
        }

        _setContracts(convertedContracts);

        if (convertedContracts.isEmpty) {
          if (!context.mounted) return;
          _setErrorMessage(AppStrings.noContractsAvailable(context)); // âœ…
        }
      } else {
        _setErrorMessage(response.message); // âœ…
      }
    } catch (e) {
      if (!context.mounted) return;
      _setErrorMessage('${AppStrings.connectionError(context)}: $e'); // âœ…
    } finally {
      _setLoading(false);
    }
  }

  // âœ… طھط¹ط¯ظٹظ„ ظ‡ط°ظ‡ ط§ظ„ط¯ط§ظ„ط© ظ„ط§ط³طھظ‚ط¨ط§ظ„ context
  Future<ApiResponse> getDownloadUrl(
      String contractId, BuildContext context) async {
    try {
      return await _adminService.getContractDownloadUrl(contractId);
    } catch (e) {
      return ApiResponse(
        success: false,
        message:
            '${AppStrings.error(context)}: $e', // âœ… ط§ظ„ط¢ظ† context ظ…ظˆط¬ظˆط¯
      );
    }
  }
}
