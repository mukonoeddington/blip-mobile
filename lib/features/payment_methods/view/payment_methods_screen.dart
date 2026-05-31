import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../shared/utils/finance_formatters.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../spaces/bloc/active_space_cubit.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.uid;
    final spaceId = context.watch<ActiveSpaceCubit>().state.activeSpaceId;

    return AppScaffold(
      title: 'Payment Methods',
      child: uid == null || spaceId == null
          ? const EmptyState(title: 'No active space')
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Payment method name',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () => _savePaymentMethod(uid, spaceId),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<PaymentMethod>>(
                    stream: context
                        .read<PaymentMethodRepository>()
                        .watchPaymentMethods(uid, spaceId),
                    builder: (context, snapshot) {
                      final methods = snapshot.data ?? const <PaymentMethod>[];
                      if (methods.isEmpty) {
                        return const EmptyState(title: 'No payment methods');
                      }
                      return ListView.separated(
                        itemCount: methods.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final method = methods[index];
                          return ListTile(
                            title: Text(slugToLabel(method.name)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => context
                                  .read<PaymentMethodRepository>()
                                  .softDeletePaymentMethod(
                                    uid,
                                    spaceId,
                                    method.id,
                                  ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _savePaymentMethod(String uid, String spaceId) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await context.read<PaymentMethodRepository>().upsertPaymentMethod(
      uid,
      spaceId,
      name,
    );
    _nameController.clear();
  }
}
