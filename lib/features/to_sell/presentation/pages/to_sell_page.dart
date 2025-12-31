import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:joblogic_todo_app/core/theme/app_theme.dart';
import 'package:joblogic_todo_app/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/bloc/to_sell_bloc.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/widgets/item_to_sell_card.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/pages/add_edit_item_page.dart';

class ToSellPage extends StatefulWidget {
  const ToSellPage({super.key});

  @override
  State<ToSellPage> createState() => _ToSellPageState();
}

class _ToSellPageState extends State<ToSellPage> {
  @override
  void initState() {
    super.initState();
    context.read<ToSellBloc>().add(const LoadItemsToSell(isSold: false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('To Sell', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.toSellColor,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          BlocBuilder<ToSellBloc, ToSellState>(
            builder: (context, state) {
              if (state is ToSellLoaded && state.isSelectionMode) {
                return Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        context.read<ToSellBloc>().add(SelectAllItems());
                      },
                      child: const Text(
                        'Select All',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: state.selectedIds.isNotEmpty
                          ? () => _confirmBulkDelete(state.selectedIds.toList())
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        context.read<ToSellBloc>().add(ToggleSelectionMode());
                      },
                    ),
                  ],
                );
              }
              return IconButton(
                icon: const Icon(Icons.checklist),
                onPressed: () {
                  context.read<ToSellBloc>().add(ToggleSelectionMode());
                },
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<ToSellBloc, ToSellState>(
        listener: (context, state) {
          if (state is ToSellLoaded && state.lastDeletedItem != null) {
            _showUndoSnackbar(state.lastDeletedItem!);
          }
        },
        builder: (context, state) {
          if (state is ToSellLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.toSellColor),
            );
          }

          if (state is ToSellError) {
            return _buildErrorState(state.message);
          }

          if (state is ToSellLoaded) {
            if (state.items.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ToSellBloc>().add(
                  LoadItemsToSell(
                    category: state.category,
                    isSold: state.isSold,
                  ),
                );
              },
              color: AppTheme.toSellColor,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  final isSelected = state.selectedIds.contains(item.id);

                  return ItemToSellCard(
                    item: item,
                    isSelectionMode: state.isSelectionMode,
                    isSelected: isSelected,
                    onTap: () {
                      if (state.isSelectionMode) {
                        context.read<ToSellBloc>().add(
                          ToggleItemSelection(item.id),
                        );
                      } else {
                        _navigateToEdit(item);
                      }
                    },
                    onLongPress: () {
                      if (!state.isSelectionMode) {
                        context.read<ToSellBloc>().add(ToggleSelectionMode());
                        context.read<ToSellBloc>().add(
                          ToggleItemSelection(item.id),
                        );
                      }
                    },
                    onDelete: () => _confirmDelete(item),
                    onSell: () => _confirmSell(item),
                  );
                },
              ),
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        backgroundColor: AppTheme.toSellColor,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sell_outlined,
            size: 80,
            color: AppTheme.textLight.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No items to sell',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the button below to add items',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _navigateToAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add First Item'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.toSellColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: AppTheme.errorColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<ToSellBloc>().add(const LoadItemsToSell());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.toSellColor,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToAdd() async {
    final result = await Navigator.push<ItemToSell>(
      context,
      MaterialPageRoute(builder: (context) => const AddEditItemPage()),
    );

    if (result != null && mounted) {
      final now = DateTime.now();
      final syncState = context.read<SyncBloc>().state;
      final isOnline = syncState is SyncIdle && syncState.isOnline;

      if (isOnline) {
        final newItem = ItemToSell(
          id: const Uuid().v4(),
          name: result.name,
          description: result.description,
          price: result.price,
          quantity: result.quantity,
          category: result.category,
          createdAt: now,
          updatedAt: now,
          isSynced: true,
        );
        context.read<ToSellBloc>().add(AddItem(newItem));
      } else {
        final itemData = {
          'id': const Uuid().v4(),
          'name': result.name,
          'description': result.description,
          'price': result.price,
          'quantity': result.quantity,
          'category': result.category,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'is_sold': 0,
          'sold_at': null,
        };
        context.read<SyncBloc>().add(CreateItemOfflineEvent(itemData));
        // Reload items to show the new item
        context.read<ToSellBloc>().add(const LoadItemsToSell(isSold: false));
      }
    }
  }

  void _navigateToEdit(ItemToSell item) async {
    final result = await Navigator.push<ItemToSell>(
      context,
      MaterialPageRoute(builder: (context) => AddEditItemPage(item: item)),
    );

    if (result != null && mounted) {
      context.read<ToSellBloc>().add(UpdateItem(result));
    }
  }

  void _confirmDelete(ItemToSell item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              this.context.read<ToSellBloc>().add(DeleteItem(item.id));
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmBulkDelete(List<String> ids) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Items'),
        content: Text('Are you sure you want to delete ${ids.length} items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              this.context.read<ToSellBloc>().add(BulkDelete(ids));
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmSell(ItemToSell item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Sold'),
        content: Text('Mark "${item.name}" as sold?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              this.context.read<SyncBloc>().add(SellItemOfflineEvent(item.id));
              this.context.read<ToSellBloc>().add(
                const LoadItemsToSell(isSold: false),
              );
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('${item.name} marked as sold'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.successColor),
            child: const Text('Sell'),
          ),
        ],
      ),
    );
  }

  void _showUndoSnackbar(ItemToSell item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} deleted'),
        backgroundColor: AppTheme.textPrimary,
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppTheme.accentColor,
          onPressed: () {
            context.read<ToSellBloc>().add(UndoDelete(item));
          },
        ),
      ),
    );
  }
}
