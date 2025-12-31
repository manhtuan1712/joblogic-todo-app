import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:joblogic_todo_app/core/theme/app_theme.dart';
import 'package:joblogic_todo_app/core/utils/date_formatter.dart';
import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/bloc/to_call_bloc.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/widgets/filter_chip_row.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/widgets/person_card.dart';

class ToCallPage extends StatefulWidget {
  const ToCallPage({super.key});

  @override
  State<ToCallPage> createState() => _ToCallPageState();
}

class _ToCallPageState extends State<ToCallPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String? _selectedPriority;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ToCallBloc>().add(const LoadPersonsToCall());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<ToCallBloc>().state;
      if (state is ToCallLoaded && state.hasMore) {
        context.read<ToCallBloc>().add(
          LoadPersonsToCall(
            page: state.currentPage + 1,
            filter: state.filter,
            priority: state.priority,
          ),
        );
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
          'To Call',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.toCallColor,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: BlocBuilder<ToCallBloc, ToCallState>(
              builder: (context, state) {
                if (state is ToCallLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.toCallColor,
                    ),
                  );
                }

                if (state is ToCallError) {
                  return _buildErrorState(state.message);
                }

                if (state is ToCallLoaded) {
                  if (state.persons.isEmpty) {
                    return _buildEmptyState();
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<ToCallBloc>().add(RefreshPersonsToCall());
                    },
                    color: AppTheme.toCallColor,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: state.persons.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.persons.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: AppTheme.toCallColor,
                              ),
                            ),
                          );
                        }

                        return PersonCard(
                          person: state.persons[index],
                          onCall: () => _makeCall(state.persons[index]),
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

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.toCallColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name or phone...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              filled: true,
              fillColor: Colors.white.withOpacity(0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            style: const TextStyle(color: Colors.white),
            onChanged: (value) {
              context.read<ToCallBloc>().add(
                FilterChanged(
                  filter: value.isEmpty ? null : value,
                  priority: _selectedPriority,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          FilterChipRow(
            selectedPriority: _selectedPriority,
            onPriorityChanged: (priority) {
              setState(() => _selectedPriority = priority);
              context.read<ToCallBloc>().add(
                FilterChanged(
                  filter: _searchController.text.isEmpty
                      ? null
                      : _searchController.text,
                  priority: priority,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          BlocBuilder<ToCallBloc, ToCallState>(
            builder: (context, state) {
              if (state is ToCallLoaded && state.lastSynced != null) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.sync,
                      size: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Last synced: ${DateFormatter.formatRelative(state.lastSynced!)}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.phone_disabled_outlined,
            size: 80,
            color: AppTheme.textLight.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No contacts to call',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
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
              context.read<ToCallBloc>().add(RefreshPersonsToCall());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.toCallColor,
            ),
          ),
        ],
      ),
    );
  }

  void _makeCall(PersonToCall person) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling ${person.name}...'),
        backgroundColor: AppTheme.toCallColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
