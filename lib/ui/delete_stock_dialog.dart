import 'package:emergent_stocks/domain/models/emergent_stock.dart';
import 'package:emergent_stocks/domain/repositories/stocks_repository.dart';
import 'package:emergent_stocks/ui/dashboard_screen.dart';
import 'package:emergent_stocks/ui/theme/liquid_glass.dart';
import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/navigation.dart';
import 'package:flutter/material.dart';

class DeleteStockDialog extends SignalConsumer {
  const DeleteStockDialog({super.key, required this.stock});
  final EmergentStock stock;

  @override
  Widget build(BuildContext context) {
    final stocksManager = stocksRepositoryProvider(context);
    final colors = Theme.of(context).colorScheme;

    return GlassDialogShell(
      title: 'Remove from bag?',
      leading: Icon(Icons.delete_outline, color: colors.error),
      onClose: context.pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            '“${stock.name}” will be deleted from this device. '
            'Emergency and expiry tracking for this item will stop.',
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: context.pop,
                child: const Text('Keep'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error.withValues(alpha: 0.85),
                ),
                onPressed: () async {
                  await stocksManager.removeStock(stock);
                  if (!context.mounted) return;
                  final appRouter = router(context);
                  context.pop();
                  appRouter.clearAndNavigate(const DashboardScreen());
                },
                child: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
