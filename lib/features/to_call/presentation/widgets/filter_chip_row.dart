import 'package:flutter/material.dart';

import 'package:joblogic_todo_app/core/theme/app_theme.dart';

class FilterChipRow extends StatelessWidget {
  final String? selectedPriority;
  final ValueChanged<String?> onPriorityChanged;

  const FilterChipRow({
    super.key,
    required this.selectedPriority,
    required this.onPriorityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final priorities = ['All', 'High', 'Medium', 'Low'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: priorities.map((priority) {
          final isSelected = (priority == 'All' && selectedPriority == null) ||
              selectedPriority?.toLowerCase() == priority.toLowerCase();

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(priority),
              selected: isSelected,
              onSelected: (_) {
                onPriorityChanged(
                  priority == 'All' ? null : priority.toLowerCase(),
                );
              },
              backgroundColor: AppTheme.toCallColor.withOpacity(0.3),
              selectedColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.toCallColor : Colors.white,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              checkmarkColor: AppTheme.toCallColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: isSelected 
                  ? BorderSide.none 
                  : BorderSide(color: Colors.white.withOpacity(0.5)),
            ),
          );
        }).toList(),
      ),
    );
  }
}

