import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../shared/theme/blip_theme.dart';
import '../../../shared/utils/finance_formatters.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../spaces/bloc/active_space_cubit.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({required this.transactionId, super.key});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.uid;
    final spaceId = context.watch<ActiveSpaceCubit>().state.activeSpaceId;

    return AppScaffold(
      title: 'Transaction',
      child: uid == null || spaceId == null
          ? const EmptyState(title: 'No active space')
          : StreamBuilder<MoneyTransaction?>(
              stream: context.read<TransactionRepository>().watchTransaction(
                uid,
                spaceId,
                transactionId,
              ),
              builder: (context, snapshot) {
                final transaction = snapshot.data;
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (transaction == null) {
                  return const EmptyState(title: 'Transaction not found');
                }
                return _TransactionDetailForm(
                  uid: uid,
                  spaceId: spaceId,
                  transaction: transaction,
                );
              },
            ),
    );
  }
}

class _TransactionDetailForm extends StatefulWidget {
  const _TransactionDetailForm({
    required this.uid,
    required this.spaceId,
    required this.transaction,
  });

  final String uid;
  final String spaceId;
  final MoneyTransaction transaction;

  @override
  State<_TransactionDetailForm> createState() => _TransactionDetailFormState();
}

class _TransactionDetailFormState extends State<_TransactionDetailForm> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late final TextEditingController _paymentMethodController;
  late String _type;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.transaction.description,
    );
    _categoryController = TextEditingController(
      text: widget.transaction.category ?? '',
    );
    _paymentMethodController = TextEditingController(
      text: widget.transaction.paymentMethod ?? '',
    );
    _type = transactionTypes.contains(widget.transaction.type)
        ? widget.transaction.type
        : unknownTransactionType;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _categoryController.dispose();
    _paymentMethodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final accent = switch (transaction.type) {
      'income' => BlipColors.income,
      'transfer' => BlipColors.neutral,
      'expense' => BlipColors.expense,
      _ => BlipColors.debt,
    };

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
                  formatMoney(transaction.amount, transaction.currency),
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: accent),
                ),
                const SizedBox(height: 8),
                Text(
                  'Created via ${transaction.createdVia ?? 'unknown'}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: unknownTransactionType,
              label: Text('Unknown'),
            ),
            ButtonSegment(value: 'expense', label: Text('Expense')),
            ButtonSegment(value: 'income', label: Text('Income')),
            ButtonSegment(value: 'transfer', label: Text('Transfer')),
          ],
          selected: {_type},
          onSelectionChanged: (selection) {
            setState(() => _type = selection.first);
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _descriptionController,
          decoration: const InputDecoration(labelText: 'Description'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _categoryController,
          decoration: const InputDecoration(labelText: 'Category slug'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _paymentMethodController,
          decoration: const InputDecoration(labelText: 'Payment method slug'),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
        const SizedBox(height: 12),
        TextButton(onPressed: _delete, child: const Text('Delete transaction')),
      ],
    );
  }

  Future<void> _save() async {
    if (!transactionTypes.contains(_type)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a transaction type first.')),
      );
      return;
    }

    await context.read<TransactionRepository>().updateTransaction(
      widget.uid,
      widget.spaceId,
      widget.transaction.id,
      type: _type,
      description: _descriptionController.text.trim(),
      category: _categoryController.text.trim(),
      paymentMethod: _paymentMethodController.text.trim(),
    );
    if (mounted) context.go('/transactions');
  }

  Future<void> _delete() async {
    await context.read<TransactionRepository>().softDeleteTransaction(
      widget.uid,
      widget.spaceId,
      widget.transaction.id,
    );
    if (mounted) context.go('/transactions');
  }
}
