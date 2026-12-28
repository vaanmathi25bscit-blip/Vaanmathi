import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/hourvia_controller.dart';

class GoalsScreen extends StatelessWidget {
  final HourviaController controller;

  const GoalsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = controller.totalHours;
    final byCategory = controller.hoursByCategory;
    final byOrg = controller.hoursByOrganization;
    final monthly = controller.monthlyReport;
    final weekly = controller.weeklyReport;
    final maxMonthHours = monthly.values.isEmpty
        ? 1.0
        : monthly.values.reduce((a, b) => a > b ? a : b);
    final weeklyGoal = controller.settings.weeklyGoalHours;
    final weekPct = weeklyGoal > 0
        ? (controller.currentWeekHours / weeklyGoal).clamp(0.0, 1.0)
        : 0.0;
    final monthlyGoal = controller.settings.monthlyGoalHours;
    final monthPct = monthlyGoal > 0
        ? (controller.currentMonthHours / monthlyGoal).clamp(0.0, 1.0)
        : 0.0;
    final yearlyGoal = controller.settings.yearlyGoalHours;
    final yearPct =
        yearlyGoal > 0 ? (controller.currentYearHours / yearlyGoal).clamp(0.0, 1.0) : 0.0;

    final badges = [
      (label: 'First Hour', threshold: 1.0, icon: Icons.flag_rounded),
      (label: '10h Helper', threshold: 10.0, icon: Icons.star_rounded),
      (label: '25h Pillar', threshold: 25.0, icon: Icons.workspace_premium_rounded),
      (label: '50h Champion', threshold: 50.0, icon: Icons.emoji_events_rounded),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Goals & Impact')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Goal Progress',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.currentWeekHours.toStringAsFixed(1)} of ${weeklyGoal.toStringAsFixed(0)} hrs (${(weekPct * 100).round()}%)',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: weekPct,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monthly Goal Progress',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.currentMonthHours.toStringAsFixed(1)} of ${monthlyGoal.toStringAsFixed(0)} hrs (${(monthPct * 100).round()}%)',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: monthPct,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Annual Goal Progress',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.currentYearHours.toStringAsFixed(1)} of ${yearlyGoal.toStringAsFixed(0)} hrs (${(yearPct * 100).round()}%)',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: yearPct,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Milestone Badges',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: badges.map((b) {
              final unlocked = total >= b.threshold;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(
                        b.icon,
                        color: unlocked
                            ? scheme.secondary
                            : scheme.onSurfaceVariant.withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          b.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: unlocked
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text(
            'Monthly Report',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: monthly.isEmpty
                  ? const Text('Log activities to see your monthly report.')
                  : Column(
                      children: monthly.entries.map((e) {
                        final parts = e.key.split('-');
                        final label = DateFormat('MMMM y').format(
                          DateTime(int.parse(parts[0]), int.parse(parts[1])),
                        );
                        final ratio = maxMonthHours > 0 ? e.value / maxMonthHours : 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${e.value.toStringAsFixed(1)} hrs',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Weekly Report',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: weekly.isEmpty
                  ? const Text('Log activities to see your weekly report.')
                  : Column(
                      children: weekly.entries.map((e) {
                        final start = e.key;
                        final end = start.add(const Duration(days: 6));
                        final rangeLabel =
                            '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d').format(end)}';
                        final weekHours = e.value
                            .fold<double>(0, (sum, x) => sum + x.hours);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    rangeLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${weekHours.toStringAsFixed(1)} hrs',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ...e.value.map(
                                (item) => Padding(
                                  padding:
                                      const EdgeInsets.only(left: 8, top: 2),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '• ${item.title}',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${item.hours.toStringAsFixed(1)}h',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Hours by Category',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: byCategory.isEmpty
                  ? const Text('Log activities to see your breakdown.')
                  : Column(
                      children: byCategory.entries.map((e) {
                        final ratio = total > 0 ? e.value / total : 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.key,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  Text('${e.value.toStringAsFixed(1)} hrs'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Top Organizations',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: byOrg.entries
                  .map(
                    (e) => ListTile(
                      leading: const Icon(Icons.apartment_rounded),
                      title: Text(e.key),
                      trailing: Text(
                        '${e.value.toStringAsFixed(1)} hrs',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
