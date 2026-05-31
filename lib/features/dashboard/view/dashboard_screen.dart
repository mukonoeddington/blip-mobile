import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../shared/services/functions_service.dart';
import '../../../shared/theme/blip_theme.dart';
import '../../../shared/utils/finance_formatters.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../spaces/bloc/active_space_cubit.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final spaceState = context.watch<ActiveSpaceCubit>().state;
    final uid = authState.uid;
    final spaceId = spaceState.activeSpaceId;

    return AppScaffold(
      title: 'Dashboard',
      showAppBar: false,
      child: uid == null || spaceId == null
          ? const EmptyState(title: 'No active space')
          : _DashboardContent(uid: uid, spaceId: spaceId),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.uid, required this.spaceId});

  final String uid;
  final String spaceId;

  @override
  Widget build(BuildContext context) {
    final transactions = context.read<TransactionRepository>();
    final debts = context.read<DebtRepository>();

    return StreamBuilder<List<MoneyTransaction>>(
      stream: transactions.watchTransactions(uid, spaceId),
      builder: (context, transactionSnapshot) {
        final items = transactionSnapshot.data ?? const <MoneyTransaction>[];
        final incomeTotals = groupTransactionsByCurrency(items, type: 'income');
        final expenseTotals = groupTransactionsByCurrency(
          items,
          type: 'expense',
        );
        final currencies = {
          for (final transaction in items) transaction.currency,
        }.toList()..sort();

        return StreamBuilder<List<Debt>>(
          stream: debts.watchOpenDebts(uid, spaceId),
          builder: (context, debtSnapshot) {
            final openDebts = debtSnapshot.data ?? const <Debt>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 112),
              children: [
                _SpaceAndQuickBlipRow(spaceId: spaceId),
                const SizedBox(height: BlipSpacing.lg),
                _SectionHeader(
                  title: 'Overview',
                  actionLabel: 'This month',
                  onAction: () {},
                ),
                const SizedBox(height: BlipSpacing.sm),
                _OverviewGrid(
                  incomeTotals: incomeTotals,
                  expenseTotals: expenseTotals,
                  incomeCount: _countByType(items, 'income'),
                  expenseCount: _countByType(items, 'expense'),
                  openDebtCount: openDebts.length,
                  currencies: currencies,
                ),
                const SizedBox(height: BlipSpacing.lg),
                const _QuickActions(),
                const SizedBox(height: BlipSpacing.lg),
                _SectionHeader(
                  title: 'Recent transactions',
                  actionLabel: 'View all',
                  onAction: () {},
                ),
                const SizedBox(height: BlipSpacing.sm),
                _RecentTransactionsCard(transactions: items.take(5).toList()),
                const SizedBox(height: BlipSpacing.lg),
                _SectionHeader(
                  title: 'Open debts',
                  actionLabel: 'View all',
                  onAction: () {},
                ),
                const SizedBox(height: BlipSpacing.sm),
                _OpenDebtsCard(openDebts: openDebts),
              ],
            );
          },
        );
      },
    );
  }

  int _countByType(List<MoneyTransaction> transactions, String type) {
    return transactions
        .where(
          (transaction) => !transaction.isDeleted && transaction.type == type,
        )
        .length;
  }
}

class _SpaceAndQuickBlipRow extends StatelessWidget {
  const _SpaceAndQuickBlipRow({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.uid;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: uid == null
                ? null
                : () => _showSpaceSwitcher(context, uid, spaceId),
            child: _SoftPill(
              icon: Icons.workspaces_outline,
              label: slugToLabel(spaceId),
            ),
          ),
        ),
        const SizedBox(width: BlipSpacing.md),
        BlipGradientButton(
          label: 'Quick Blip',
          onPressed: () => _showQuickBlipDialog(context),
        ),
      ],
    );
  }
}

Future<void> _showSpaceSwitcher(
  BuildContext context,
  String uid,
  String activeSpaceId,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: BlipColors.elevatedSurface,
    builder: (context) {
      final spaces = context.read<SpaceRepository>();
      final users = context.read<UserRepository>();

      return SafeArea(
        child: StreamBuilder<List<Space>>(
          stream: spaces.watchSpaces(uid),
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <Space>[];
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No spaces found'),
              );
            }
            return ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  'Switch spaces',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (final space in items)
                  ListTile(
                    title: Text(space.name),
                    subtitle: Text(space.slug),
                    leading: Icon(
                      space.id == activeSpaceId
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: space.id == activeSpaceId
                          ? BlipColors.purpleLight
                          : BlipColors.secondaryText,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showRenameSpaceDialog(
                        context,
                        uid,
                        space.id,
                        space.name,
                      ),
                    ),
                    onTap: () async {
                      await users.setActiveSpace(uid, space.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
              ],
            );
          },
        ),
      );
    },
  );
}

Future<void> _showRenameSpaceDialog(
  BuildContext context,
  String uid,
  String spaceId,
  String currentName,
) {
  final controller = TextEditingController(text: currentName);
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Rename space'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Space name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              await context.read<SpaceRepository>().renameSpace(
                uid,
                spaceId,
                name,
              );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  ).whenComplete(controller.dispose);
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({
    required this.incomeTotals,
    required this.expenseTotals,
    required this.incomeCount,
    required this.expenseCount,
    required this.openDebtCount,
    required this.currencies,
  });

  final Map<String, double> incomeTotals;
  final Map<String, double> expenseTotals;
  final int incomeCount;
  final int expenseCount;
  final int openDebtCount;
  final List<String> currencies;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: BlipSpacing.sm,
      crossAxisSpacing: BlipSpacing.sm,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.28,
      children: [
        _MetricCard(
          title: 'Total Income',
          values: _formatTotals(incomeTotals),
          detail: '$incomeCount records',
          icon: Icons.arrow_upward_rounded,
          accent: BlipColors.income,
        ),
        _MetricCard(
          title: 'Total Expenses',
          values: _formatTotals(expenseTotals),
          detail: '$expenseCount records',
          icon: Icons.arrow_downward_rounded,
          accent: BlipColors.expense,
        ),
        _MetricCard(
          title: 'Open Debts',
          values: ['$openDebtCount'],
          detail: 'Outstanding records',
          icon: Icons.handshake_outlined,
          accent: BlipColors.debt,
        ),
        _MetricCard(
          title: 'Currencies',
          values: ['${currencies.length}'],
          detail: currencies.isEmpty
              ? 'No currencies yet'
              : currencies.join(', '),
          icon: Icons.currency_exchange_rounded,
          accent: BlipColors.neutral,
        ),
      ],
    );
  }

  List<String> _formatTotals(Map<String, double> totals) {
    if (totals.isEmpty) return ['0'];
    final entries = totals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return [for (final entry in entries) formatMoney(entry.value, entry.key)];
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.values,
    required this.detail,
    required this.icon,
    required this.accent,
  });

  final String title;
  final List<String> values;
  final String detail;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return _BlipCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBubble(icon: icon, color: accent, size: 30),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: BlipColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final value in values.take(3))
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: values.length > 1 ? 15 : 18,
                      height: 1.15,
                      color: value.startsWith('-') ? BlipColors.expense : null,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  const _RecentTransactionsCard({required this.transactions});

  final List<MoneyTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    return _BlipCard(
      padding: EdgeInsets.zero,
      child: transactions.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(BlipSpacing.lg),
              child: Text('No transactions yet'),
            )
          : Column(
              children: [
                for (final transaction in transactions) ...[
                  _TransactionRow(transaction: transaction),
                  if (transaction != transactions.last)
                    const Divider(height: 1, indent: 70),
                ],
              ],
            ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final MoneyTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final (color, sign, icon) = switch (transaction.type) {
      'income' => (BlipColors.income, '+', Icons.arrow_downward_rounded),
      'expense' => (BlipColors.expense, '-', Icons.arrow_upward_rounded),
      'transfer' => (BlipColors.neutral, '', Icons.swap_horiz_rounded),
      _ => (BlipColors.debt, '', Icons.help_outline_rounded),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BlipSpacing.md,
        vertical: BlipSpacing.sm,
      ),
      child: Row(
        children: [
          _IconBubble(
            icon: icon,
            color: transaction.type == 'expense' ? BlipColors.purple : color,
          ),
          const SizedBox(width: BlipSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description.isEmpty
                      ? slugToLabel(transaction.type)
                      : transaction.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.category == null
                      ? slugToLabel(transaction.type)
                      : slugToLabel(transaction.category!),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: BlipSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                [
                  if (sign.isNotEmpty) sign,
                  formatMoney(transaction.amount, transaction.currency),
                ].join(' '),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text('Recent', style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpenDebtsCard extends StatelessWidget {
  const _OpenDebtsCard({required this.openDebts});

  final List<Debt> openDebts;

  @override
  Widget build(BuildContext context) {
    if (openDebts.isEmpty) {
      return const _BlipCard(child: Text('No open debts'));
    }

    final debt = openDebts.first;
    return _BlipCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: BlipColors.income.withValues(alpha: 0.22),
            foregroundColor: BlipColors.primaryText,
            child: Text(_initialsFor(debt.personName)),
          ),
          const SizedBox(width: BlipSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.personName,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  debt.direction == 'owed_to_user' ? 'Owes you' : 'You owe',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(debt.outstandingAmount, debt.currency),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: BlipColors.income,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${openDebts.length} records',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(width: BlipSpacing.sm),
          const Icon(
            Icons.chevron_right_rounded,
            color: BlipColors.secondaryText,
          ),
        ],
      ),
    );
  }

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick actions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: BlipSpacing.sm),
        Row(
          children: [
            _QuickActionButton(
              label: 'Add expense',
              icon: Icons.remove_circle_outline,
              color: BlipColors.expense,
              onTap: () => _showStructuredQuickAction(context, 'expense'),
            ),
            const SizedBox(width: BlipSpacing.sm),
            _QuickActionButton(
              label: 'Add income',
              icon: Icons.add_circle_outline,
              color: BlipColors.income,
              onTap: () => _showStructuredQuickAction(context, 'income'),
            ),
            const SizedBox(width: BlipSpacing.sm),
            _QuickActionButton(
              label: 'New debt',
              icon: Icons.groups_outlined,
              color: BlipColors.neutral,
              onTap: () =>
                  _showStructuredQuickAction(context, 'borrowed_from_someone'),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(BlipRadii.button),
        onTap: onTap,
        child: _BlipCard(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: BlipSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(color: BlipColors.purpleLight),
          ),
        ),
      ],
    );
  }
}

class _SoftPill extends StatelessWidget {
  const _SoftPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: BlipColors.elevatedSurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlipColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: BlipColors.purpleLight, size: 18),
          const SizedBox(width: BlipSpacing.sm),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(width: BlipSpacing.sm),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: BlipColors.secondaryText,
          ),
        ],
      ),
    );
  }
}

class _BlipCard extends StatelessWidget {
  const _BlipCard({
    required this.child,
    this.padding = const EdgeInsets.all(BlipSpacing.md),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(padding: padding, child: child),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({
    required this.icon,
    this.color = BlipColors.purpleLight,
    this.size = 38,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: size * 0.53),
    );
  }
}

Future<void> _showQuickBlipDialog(BuildContext context) {
  return _showMoneyEventDialog(
    context,
    title: 'Quick Blip',
    hintText: 'e.g. Fuel ZAR 500 cash',
    payloadBuilder: (text) => {'text': text},
  );
}

Future<void> _showStructuredQuickAction(
  BuildContext context,
  String actionType,
) {
  return _showMoneyEventDialog(
    context,
    title: slugToLabel(actionType),
    hintText: 'Describe it in one line',
    payloadBuilder: (text) => {'text': text, 'actionType': actionType},
  );
}

Future<void> _showMoneyEventDialog(
  BuildContext context, {
  required String title,
  required String hintText,
  required Map<String, Object?> Function(String text) payloadBuilder,
}) {
  final controller = TextEditingController();
  final parentContext = context;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(hintText: hintText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              final spaceId = parentContext
                  .read<ActiveSpaceCubit>()
                  .state
                  .activeSpaceId;
              if (spaceId == null) return;

              try {
                await parentContext.read<FunctionsService>().createMoneyEvent(
                  FunctionRequest(
                    spaceId: spaceId,
                    payload: payloadBuilder(text),
                  ),
                );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (parentContext.mounted) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(content: Text('Blip captured.')),
                  );
                }
              } on Object catch (error) {
                if (!parentContext.mounted) return;
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(content: Text('Could not capture blip: $error')),
                );
              }
            },
            child: const Text('Capture'),
          ),
        ],
      );
    },
  ).whenComplete(controller.dispose);
}
