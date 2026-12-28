import 'package:flutter/material.dart';
import '../models/volunteer_entry.dart';
import '../providers/hourvia_controller.dart';
import '../widgets/entry_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  final HourviaController controller;
  final VoidCallback onAddTap;
  final void Function(VolunteerEntry entry) onEditTap;
  final VoidCallback onViewAllTap;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onAddTap,
    required this.onEditTap,
    required this.onViewAllTap,
  });

  void _showNotificationsSheet(BuildContext context) {
    final pending = controller.entries
        .where((e) => e.status == VolunteerStatus.pending)
        .toList();
    final weekLeft = (controller.settings.weeklyGoalHours -
            controller.currentWeekHours)
        .clamp(0.0, double.infinity);

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reminders & Notifications',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            if (weekLeft > 0)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.schedule_rounded,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                  title: const Text('Update your volunteer hours'),
                  subtitle: Text(
                    '${weekLeft.toStringAsFixed(1)} hrs left to reach your weekly goal.',
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onAddTap();
                    },
                    child: const Text('Log'),
                  ),
                ),
              ),
            if (pending.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.check_circle_outline_rounded),
                  title: Text('All caught up!'),
                  subtitle: Text('No pending volunteer activities.'),
                ),
              )
            else
              ...pending.map(
                (entry) => Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.hourglass_top_rounded,
                      color: Theme.of(ctx).colorScheme.secondary,
                    ),
                    title: Text(entry.title),
                    subtitle: Text(
                      'Pending at ${entry.organization} (${entry.hours.toStringAsFixed(1)} hrs)',
                    ),
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onEditTap(entry);
                      },
                      child: const Text('Review'),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final monthlyHours = controller.currentMonthHours;
    final goal = controller.settings.monthlyGoalHours;
    final progress = goal > 0 ? monthlyHours / goal : 0.0;
    final recent = controller.entries.take(5).toList();
    final reminderCount = controller.pendingActivitiesCount +
        (controller.currentWeekHours < controller.settings.weeklyGoalHours
            ? 1
            : 0);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hourvia',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
            ),
            Text(
              'Hi, ${controller.settings.volunteerName}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showNotificationsSheet(context),
            tooltip: 'Reminders',
            icon: Badge.count(
              count: reminderCount,
              isLabelVisible: reminderCount > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Gradient Hero Card: Total Volunteer Hours + Monthly Progress
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary, scheme.tertiary],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Volunteer Hours',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${controller.totalHours.toStringAsFixed(1)} hrs',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${monthlyHours.toStringAsFixed(1)} / ${goal.toStringAsFixed(0)} hrs this month',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: ProgressRing(
                    progress: progress,
                    centerValue: '${(progress * 100).clamp(0, 100).round()}%',
                    centerLabel: 'goal',
                    size: 78,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Completed & Pending Activities Summary
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Completed Activities',
                  value: '${controller.completedActivitiesCount}',
                  icon: Icons.check_circle_rounded,
                  accentColor: scheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Pending Activities',
                  value: '${controller.pendingActivitiesCount}',
                  icon: Icons.hourglass_top_rounded,
                  accentColor: scheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Records',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              TextButton(
                onPressed: onViewAllTap,
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.volunteer_activism_outlined,
                        size: 36, color: scheme.primary),
                    const SizedBox(height: 8),
                    const Text('No volunteer records yet.'),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: onAddTap,
                      child: const Text('Log your first hours'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...recent.map(
              (entry) => EntryTile(
                entry: entry,
                onTap: () => onEditTap(entry),
                onToggleStatus: () => controller.toggleStatus(entry.id),
              ),
            ),
        ],
      ),
    );
  }
}
