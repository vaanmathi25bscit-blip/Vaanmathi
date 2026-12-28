import 'package:flutter_test/flutter_test.dart';
import 'package:hourvia/models/volunteer_entry.dart';
import 'package:hourvia/models/volunteer_settings.dart';
import 'package:hourvia/providers/hourvia_controller.dart';
import 'package:hourvia/services/storage_service.dart';

class _InMemoryStorage extends StorageService {
  List<VolunteerEntry> _entries = [];
  VolunteerSettings _settings = const VolunteerSettings();

  @override
  Future<List<VolunteerEntry>> loadEntries() async => List.of(_entries);

  @override
  Future<void> saveEntries(List<VolunteerEntry> entries) async {
    _entries = List.of(entries);
  }

  @override
  Future<VolunteerSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(VolunteerSettings settings) async {
    _settings = settings;
  }
}

void main() {
  test('HourviaController adds, verifies, filters, exports, and deletes entries',
      () async {
    final controller = HourviaController(storage: _InMemoryStorage());
    await controller.init();

    final entry = VolunteerEntry(
      id: 't1',
      title: 'Community Garden Weeding',
      organization: 'Westside Gardens',
      category: VolunteerCategories.environment,
      date: DateTime.now(),
      hours: 3.0,
      status: VolunteerStatus.pending,
      createdAt: DateTime.now(),
    );

    await controller.addEntry(entry);
    expect(controller.entries.length, 1);
    expect(controller.totalHours, 3.0);
    expect(controller.verifiedHours, 0.0);

    await controller.toggleStatus('t1');
    expect(controller.verifiedHours, 3.0);

    controller.setSearchQuery('westside');
    expect(controller.filteredEntries.length, 1);

    controller.setSelectedCategory(VolunteerCategories.education);
    expect(controller.filteredEntries.length, 0);

    expect(controller.toCsv(), contains('Community Garden Weeding'));

    await controller.deleteEntry('t1');
    expect(controller.entries, isEmpty);
  });
}
