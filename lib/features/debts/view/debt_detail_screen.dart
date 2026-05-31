import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../shared/theme/blip_theme.dart';
import '../../../shared/utils/finance_formatters.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../spaces/bloc/active_space_cubit.dart';

class DebtDetailScreen extends StatelessWidget {
  const DebtDetailScreen({required this.debtId, super.key});

  final String debtId;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.uid;
    final spaceId = context.watch<ActiveSpaceCubit>().state.activeSpaceId;

    return AppScaffold(
      title: 'Debt',
      child: uid == null || spaceId == null
          ? const EmptyState(title: 'No active space')
          : StreamBuilder<Debt?>(
              stream: context.read<DebtRepository>().watchDebt(
                uid,
                spaceId,
                debtId,
              ),
              builder: (context, debtSnapshot) {
                final debt = debtSnapshot.data;
                if (debtSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (debt == null) {
                  return const EmptyState(title: 'Debt not found');
                }
                return _DebtDetail(uid: uid, spaceId: spaceId, debt: debt);
              },
            ),
    );
  }
}

class _DebtDetail extends StatelessWidget {
  const _DebtDetail({
    required this.uid,
    required this.spaceId,
    required this.debt,
  });

  final String uid;
  final String spaceId;
  final Debt debt;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.personName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  debt.direction == 'owed_to_user' ? 'Owes you' : 'You owe',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Text(
                  formatMoney(debt.outstandingAmount, debt.currency),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: debt.isSettled ? BlipColors.income : BlipColors.debt,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Original: ${formatMoney(debt.originalAmount, debt.currency)}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Payments', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        StreamBuilder<List<DebtPayment>>(
          stream: context.read<DebtRepository>().watchDebtPayments(
            uid,
            spaceId,
            debtId: debt.id,
          ),
          builder: (context, snapshot) {
            final payments = snapshot.data ?? const <DebtPayment>[];
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (payments.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No payments recorded yet'),
                ),
              );
            }
            return Card(
              child: Column(
                children: [
                  for (final payment in payments) ...[
                    ListTile(
                      title: Text(slugToLabel(payment.direction)),
                      subtitle: Text(payment.personName),
                      trailing: Text(
                        formatMoney(payment.amount, payment.currency),
                      ),
                    ),
                    if (payment != payments.last) const Divider(height: 1),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
