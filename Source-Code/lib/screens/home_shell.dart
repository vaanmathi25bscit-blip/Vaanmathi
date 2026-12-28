import 'package:flutter/material.dart';
import '../models/volunteer_entry.dart';
import '../providers/hourvia_controller.dart';
import 'activities_screen.dart';
import 'dashboard_screen.dart';
import 'entry_form_sheet.dart';
import 'goals_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  final HourviaController controller;

  const HomeShell({super.key, required this.controller});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _openEntryForm([VolunteerEntry? existing]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => EntryFormSheet(
        existing: existing,
        onSave: (entry) async {
          if (existing == null) {
            await widget.controller.addEntry(entry);
          } else {
            await widget.controller.updateEntry(entry);
          }
        },
        onDelete: existing == null
            ? null
            : () async {
                await widget.controller.deleteEntry(existing.id);
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.isLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screens = [
      DashboardScreen(
        controller: widget.controller,
        onAddTap: () => _openEntryForm(),
        onEditTap: _openEntryForm,
        onViewAllTap: () => setState(() => _index = 1),
      ),
      ActivitiesScreen(
        controller: widget.controller,
        onAddTap: () => _openEntryForm(),
        onEditTap: _openEntryForm,
      ),
      GoalsScreen(controller: widget.controller),
      ProfileScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      floatingActionButton: _index <= 1
          ? FloatingActionButton.extended(
              onPressed: () => _openEntryForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Log Hours'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt_rounded),
            label: 'Log',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
