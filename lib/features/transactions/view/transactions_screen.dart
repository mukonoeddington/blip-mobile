import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../shared/utils/finance_formatters.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../spaces/bloc/active_space_cubit.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.uid;
    final spaceId = context.watch<ActiveSpaceCubit>().state.activeSpaceId;

    return AppScaffold(
      title: 'Transactions',
      child: uid == null || spaceId == null
          ? const EmptyState(title: 'No active space')
          : StreamBuilder<List<MoneyTransaction>>(
              stream: context.read<TransactionRepository>().watchTransactions(
                uid,
                spaceId,
              ),
              builder: (context, snapshot) {
                final transactions =
                    snapshot.data ?? const <MoneyTransaction>[];
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (transactions.isEmpty) {
                  return const EmptyState(
                    title: 'No transactions',
                    message:
                        'WhatsApp and future app captures will appear here.',
                  );
                }
                return ListView.separated(
                  itemCount: transactions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return ListTile(
                      title: Text(
                        transaction.description.isEmpty
                            ? 'Untitled'
                            : transaction.description,
                      ),
                      subtitle: Text(
                        [
                          transaction.type,
                          if (transaction.category != null)
                            slugToLabel(transaction.category!),
                          if (transaction.paymentMethod != null)
                            slugToLabel(transaction.paymentMethod!),
                        ].join(' | '),
                      ),
                      trailing: Text(
                        formatMoney(transaction.amount, transaction.currency),
                      ),
                      onTap: () =>
                          context.go('/transactions/${transaction.id}'),
                    );
                  },
                );
              },
            ),
    );
  }
}
