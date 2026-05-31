import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../shared/utils/finance_formatters.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../spaces/bloc/active_space_cubit.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _nameController = TextEditingController();
  String _type = 'expense';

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
      title: 'Categories',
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
                            labelText: 'Category name',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _type,
                        items: const [
                          DropdownMenuItem(
                            value: 'expense',
                            child: Text('Expense'),
                          ),
                          DropdownMenuItem(
                            value: 'income',
                            child: Text('Income'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _type = value);
                        },
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () => _saveCategory(uid, spaceId),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<FinanceCategory>>(
                    stream: context.read<CategoryRepository>().watchCategories(
                      uid,
                      spaceId,
                    ),
                    builder: (context, snapshot) {
                      final categories =
                          snapshot.data ?? const <FinanceCategory>[];
                      if (categories.isEmpty) {
                        return const EmptyState(title: 'No categories');
                      }
                      return ListView.separated(
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          return ListTile(
                            title: Text(slugToLabel(category.name)),
                            subtitle: Text(category.type),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => context
                                  .read<CategoryRepository>()
                                  .softDeleteCategory(
                                    uid,
                                    spaceId,
                                    category.id,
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

  Future<void> _saveCategory(String uid, String spaceId) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await context.read<CategoryRepository>().upsertCategory(
      uid,
      spaceId,
      name: name,
      type: _type,
    );
    _nameController.clear();
  }
}
