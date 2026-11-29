import 'package:flutter/material.dart';

import '../team_crud_template.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.items,
    required this.busy,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onCheckout,
  });

  final List<Competition> items;
  final bool busy;
  final VoidCallback onAdd;
  final ValueChanged<Competition> onEdit;
  final ValueChanged<Competition> onDelete;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final total = items.fold(0, (sum, item) => sum + item.price);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My customized list',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  children: [
                    Text(
                        '${items.length} ${items.length == 1 ? itemNoun : "${itemNoun}s"}'),
                    TextButton.icon(
                      key: const ValueKey('addCompetition'),
                      onPressed: busy ? null : onAdd,
                      icon: const Icon(Icons.add),
                      label: const Text('Add $itemNoun'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (busy) const SliverToBoxAdapter(child: LinearProgressIndicator()),
        if (items.isEmpty && !busy)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shopping_bag_outlined,
                        size: 48, color: Color(0xFF096C73)),
                    SizedBox(height: 12),
                    Text('Your list is empty',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('Register from Explore or add your own $itemNoun.',
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                key: ValueKey(item.id),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 8, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(item.icon, color: const Color(0xFF096C73)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(item.name,
                                  style:
                                      Theme.of(context).textTheme.titleMedium)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${item.category} · ${formatRupiah(item.price)}'),
                      if (item.deadline.isNotEmpty)
                        Text('Registration deadline · ${item.deadline}'),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(children: [
                          IconButton(
                            key: ValueKey('edit-${item.id}'),
                            tooltip: 'Edit ${item.name}',
                            onPressed: busy ? null : () => onEdit(item),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            key: ValueKey('delete-${item.id}'),
                            tooltip: 'Delete ${item.name}',
                            onPressed: busy ? null : () => onDelete(item),
                            icon: Icon(Icons.delete_outline,
                                color: Theme.of(context).colorScheme.error),
                          ),
                        ]),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (items.isNotEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Text('Total payment',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(formatRupiah(total),
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF096C73))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: busy ? null : onCheckout,
                        icon: const Icon(Icons.credit_card),
                        label: const Text('Checkout'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
