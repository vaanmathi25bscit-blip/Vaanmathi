import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/volunteer_entry.dart';
import '../providers/hourvia_controller.dart';
import '../widgets/entry_tile.dart';

class ActivitiesScreen extends StatelessWidget {
  final HourviaController controller;
  final VoidCallback onAddTap;
  final void Function(VolunteerEntry entry) onEditTap;

  const ActivitiesScreen({
    super.key,
    required this.controller,
    required this.onAddTap,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categories = ['All', ...VolunteerCategories.all];
    final items = controller.filteredEntries;

    // Group entries by "Month Year"
    final grouped = <String, List<VolunteerEntry>>{};
    for (final entry in items) {
      final key = DateFormat('MMMM y').format(entry.date);
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Volunteer History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: controller.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Search by name, organization, or date...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final selected = controller.selectedCategory == cat;
                return FilterChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => controller.setSelectedCategory(cat),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: controller.selectedStatus,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All Status')),
                      DropdownMenuItem(value: 'verified', child: Text('Verified')),
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.setSelectedStatus(v);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: controller.selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) controller.setSelectedDate(picked);
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    controller.selectedDate == null
                        ? 'Date'
                        : DateFormat('MMM d').format(controller.selectedDate!),
                  ),
                ),
                if (controller.selectedDate != null ||
                    controller.selectedStatus != 'All' ||
                    controller.selectedCategory != 'All')
                  IconButton(
                    tooltip: 'Clear filters',
                    onPressed: controller.clearFilters,
                    icon: const Icon(Icons.filter_alt_off_rounded, size: 20),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No matching volunteer history.'),
                        const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: controller.selectedStatus,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All Status')),
                      DropdownMenuItem(value: 'verified', child: Text('Verified')),
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.setSelectedStatus(v);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: controller.selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) controller.setSelectedDate(picked);
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    controller.selectedDate == null
                        ? 'Date'
                        : DateFormat('MMM d').format(controller.selectedDate!),
                  ),
                ),
                if (controller.selectedDate != null ||
                    controller.selectedStatus != 'All' ||
                    controller.selectedCategory != 'All')
                  IconButton(
                    tooltip: 'Clear filters',
                    onPressed: controller.clearFilters,
                    icon: const Icon(Icons.filter_alt_off_rounded, size: 20),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
                        TextButton(
                          onPressed: onAddTap,
                          child: const Text('Log new hours'),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    children: grouped.entries.expand((group) {
                      final monthHours = group.value
                          .fold<double>(0, (sum, e) => sum + e.hours);
                      return [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                group.key,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                              Text(
                                '${monthHours.toStringAsFixed(1)} hrs',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        ...group.value.map(
                          (entry) => EntryTile(
                            entry: entry,
                            onTap: () => onEditTap(entry),
                            onToggleStatus: () =>
                                controller.toggleStatus(entry.id),
                          ),
                        ),
                      ];
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
