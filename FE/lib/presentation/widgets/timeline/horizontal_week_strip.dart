import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/timeline_bloc.dart';

class HorizontalWeekStrip extends StatelessWidget {
  const HorizontalWeekStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimelineBloc, TimelineState>(
      buildWhen: (previous, current) {
        if (previous is TimelineLoaded && current is TimelineLoaded) {
          return previous.selectedDate != current.selectedDate;
        }
        return true;
      },
      builder: (context, state) {
        if (state is! TimelineLoaded) return const SizedBox(height: 80);

        final selectedDate = state.selectedDate;
        final now = DateTime.now();
        final scheme = Theme.of(context).colorScheme;
        final endOfMonth = DateTime(now.year, now.month + 1, 0);
        final int totalDays =
            endOfMonth
                .difference(DateTime(now.year, now.month, now.day))
                .inDays +
            1;

        return Container(
          height: 86,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.surfaceContainerLow,
                Theme.of(context).colorScheme.surfaceContainerHighest,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: totalDays,
            itemBuilder: (context, index) {
              final date = DateTime(
                now.year,
                now.month,
                now.day,
              ).add(Duration(days: index));
              final isSelected =
                  date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day;

              final isToday =
                  date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;

              return GestureDetector(
                onTap: () {
                  context.read<TimelineBloc>().add(ChangeSelectedDate(date));
                },
                child: Container(
                  width: 70,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? scheme.primary
                        : isToday
                        ? scheme.primaryContainer.withValues(alpha: 0.48)
                        : scheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? scheme.primary
                          : isToday
                          ? scheme.primary.withValues(alpha: 0.55)
                          : scheme.outlineVariant,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.shadow.withValues(
                          alpha: isSelected ? 0.14 : 0.06,
                        ),
                        blurRadius: isSelected ? 14 : 8,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        [
                          'CN',
                          'T2',
                          'T3',
                          'T4',
                          'T5',
                          'T6',
                          'T7',
                        ][date.weekday % 7],
                        style: TextStyle(
                          color: isSelected
                              ? scheme.onPrimary
                              : isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected
                              ? scheme.onPrimary
                              : isToday
                              ? scheme.primary
                              : scheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isToday && !isSelected) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
