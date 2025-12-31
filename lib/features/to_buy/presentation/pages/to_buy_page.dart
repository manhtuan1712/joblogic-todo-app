import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:joblogic_todo_app/core/theme/app_theme.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/bloc/to_buy_bloc.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/widgets/item_to_buy_card.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/pages/item_detail_page.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/pages/wishlist_page.dart';

class ToBuyPage extends StatefulWidget {
  const ToBuyPage({super.key});

  @override
  State<ToBuyPage> createState() => _ToBuyPageState();
}

class _ToBuyPageState extends State<ToBuyPage> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedCategory;
  String _sortBy = 'createdAt';
  bool _ascending = false;

  final List<String> _categories = [
    'All',
    'Electronics',
    'Clothing',
    'Food',
    'Home',
    'Books',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ToBuyBloc>().add(const LoadItemsToBuy());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<ToBuyBloc>().state;
      if (state is ToBuyLoaded && state.hasMore) {
        context.read<ToBuyBloc>().add(LoadItemsToBuy(
              page: state.currentPage + 1,
              category: state.category,
              sortBy: state.sortBy,
              ascending: state.ascending,
            ));
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text(
          'To Buy',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.toBuyColor,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          BlocBuilder<ToBuyBloc, ToBuyState>(
            builder: (context, state) {
              int wishlistCount = 0;
              if (state is ToBuyLoaded) {
                wishlistCount = state.wishlist.length;
              }
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.favorite_outline),
                    onPressed: () => _navigateToWishlist(),
                  ),
                  if (wishlistCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$wishlistCount',
                          style: TextStyle(
                            color: AppTheme.toBuyColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: BlocBuilder<ToBuyBloc, ToBuyState>(
              builder: (context, state) {
                if (state is ToBuyLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.toBuyColor,
                    ),
                  );
                }

                if (state is ToBuyError) {
                  return _buildErrorState(state.message);
                }

                if (state is ToBuyLoaded) {
                  if (state.items.isEmpty) {
                    return _buildEmptyState();
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<ToBuyBloc>().add(LoadItemsToBuy(
                            category: _selectedCategory,
                            sortBy: _sortBy,
                            ascending: _ascending,
                            refresh: true,
                          ));
                    },
                    color: AppTheme.toBuyColor,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: state.items.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.items.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: AppTheme.toBuyColor,
                              ),
                            ),
                          );
                        }

                        final item = state.items[index];
                        final isInWishlist = state.isInWishlist(item.id);

                        return ItemToBuyCard(
                          item: item,
                          isInWishlist: isInWishlist,
                          onTap: () => _navigateToDetail(item),
                          onWishlistToggle: () => _toggleWishlist(item, isInWishlist),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      color: AppTheme.toBuyColor,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = (category == 'All' && _selectedCategory == null) ||
              _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category == 'All' ? null : category;
                });
                context.read<ToBuyBloc>().add(CategoryChanged(
                      category == 'All' ? null : category,
                    ));
              },
              backgroundColor: AppTheme.toBuyColor.withOpacity(0.3),
              selectedColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.toBuyColor : Colors.white,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
              checkmarkColor: AppTheme.toBuyColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: isSelected 
                  ? BorderSide.none 
                  : BorderSide(color: Colors.white.withOpacity(0.5)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: AppTheme.textLight.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No items to buy',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pull to refresh or adjust your filters',
            style: Theme.of(context).textTheme.bodyMedium,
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
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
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
              context.read<ToBuyBloc>().add(const LoadItemsToBuy(refresh: true));
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.toBuyColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sort by',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildSortOption('Name', 'name'),
              _buildSortOption('Price', 'price'),
              _buildSortOption('Rating', 'rating'),
              _buildSortOption('Newest', 'createdAt'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _ascending = true);
                        Navigator.pop(context);
                        _applySort();
                      },
                      icon: const Icon(Icons.arrow_upward),
                      label: const Text('Ascending'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _ascending = false);
                        Navigator.pop(context);
                        _applySort();
                      },
                      icon: const Icon(Icons.arrow_downward),
                      label: const Text('Descending'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String label, String value) {
    final isSelected = _sortBy == value;
    return ListTile(
      title: Text(label),
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? AppTheme.toBuyColor : AppTheme.textLight,
      ),
      onTap: () {
        setState(() => _sortBy = value);
        Navigator.pop(context);
        _applySort();
      },
    );
  }

  void _applySort() {
    context.read<ToBuyBloc>().add(SortChanged(
          sortBy: _sortBy,
          ascending: _ascending,
        ));
  }

  void _navigateToDetail(ItemToBuy item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemDetailPage(item: item),
      ),
    );
  }

  void _navigateToWishlist() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WishlistPage(),
      ),
    );
  }

  void _toggleWishlist(ItemToBuy item, bool isInWishlist) {
    if (isInWishlist) {
      context.read<ToBuyBloc>().add(RemoveItemFromWishlist(item.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.name} removed from wishlist'),
          backgroundColor: AppTheme.textPrimary,
        ),
      );
    } else {
      context.read<ToBuyBloc>().add(AddItemToWishlist(item));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.name} added to wishlist'),
          backgroundColor: AppTheme.toBuyColor,
        ),
      );
    }
  }
}

