import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class DateSelectorBar extends StatelessWidget {
  const DateSelectorBar({
    super.key,
    required this.dates,
    required this.selectedDate,
    required this.labelBuilder,
    required this.onSelectDate,
  });

  final List<DateTime> dates;
  final DateTime? selectedDate;
  final String Function(DateTime) labelBuilder;
  final ValueChanged<DateTime> onSelectDate;

  bool _isSameDay(DateTime a, DateTime? b) {
    if (b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, idx) {
          final date = dates[idx];
          final selected = _isSameDay(date, selectedDate);
          return ChoiceChip(
            label: Text(labelBuilder(date)),
            selected: selected,
            selectedColor: AppColors.primary,
            onSelected: (_) => onSelectDate(date),
            visualDensity: VisualDensity.compact,
          );
        },
      ),
    );
  }
}

