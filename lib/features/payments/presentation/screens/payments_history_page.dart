import 'package:katib/app/localization/resources.dart';
import 'package:katib/core/common/widgets/material_card.dart';
import 'package:katib/core/helpers/common_helper.dart';
import 'package:katib/features/contract/presentation/screens/contract_detail_page.dart';
import 'package:katib/features/payments/presentation/payments_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PaymentsHistoryPage extends StatefulWidget {
  static const String routeName = '/payments';

  const PaymentsHistoryPage({super.key});

  @override
  State<PaymentsHistoryPage> createState() => _PaymentsHistoryPageState();
}

class _PaymentsHistoryPageState extends State<PaymentsHistoryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<PaymentsProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final resources = Resources.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          resources?.translate('payments.history.title') ??
              'Transaction History',
        ),
      ),
      body: Consumer<PaymentsProvider>(
        builder: (context, provider, _) {
          if (provider.isBusy && provider.history.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null && provider.history.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(provider.errorMessage!),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: provider.loadHistory,
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      resources?.translate('contract.retry') ?? 'Retry',
                    ),
                  ),
                ],
              ),
            );
          }
          if (provider.history.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  resources?.translate('payments.history.empty') ??
                      'Payments you record will appear here.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadHistory,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final (payment, contract) = provider.history[index];
                return MaterialCard(
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.payments_outlined),
                    ),
                    title: Text(
                      '${payment.amount.toStringAsFixed(2)} ${contract.currency}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${contract.lenderName} → ${contract.borrowerName}',
                        ),
                        Text(CommonHelper.formatDate(payment.paymentDate)),
                        if (payment.notes != null && payment.notes!.isNotEmpty)
                          Text(
                            payment.notes!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.of(context).pushNamed(
                        ContractDetailPage.routeName,
                        arguments: contract,
                      );
                      if (mounted) await provider.loadHistory();
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
