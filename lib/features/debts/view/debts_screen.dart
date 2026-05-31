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

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.uid;
    final spaceId = context.watch<ActiveSpaceCubit>().state.activeSpaceId;

    return AppScaffold(
      title: 'Debts',
      child: uid == null || spaceId == null
          ? const EmptyState(title: 'No active space')
          : StreamBuilder<List<Debt>>(
              stream: context.read<DebtRepository>().watchOpenDebts(
                uid,
                spaceId,
              ),
              builder: (context, snapshot) {
                final debts = snapshot.data ?? const <Debt>[];
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (debts.isEmpty) {
                  return const EmptyState(
                    title: 'No open debts',
                    message:
                        'Debt records created by WhatsApp will appear here.',
                  );
                }
                return ListView.separated(
                  itemCount: debts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final debt = debts[index];
                    return ListTile(
                      title: Text(debt.personName),
                      subtitle: Text(
                        '${slugToLabel(debt.direction)} - ${debt.status}',
                      ),
                      trailing: Text(
                        formatMoney(debt.outstandingAmount, debt.currency),
                      ),
                      onTap: () => context.go('/debts/${debt.id}'),
                    );
                  },
                );
              },
            ),
    );
  }
}
