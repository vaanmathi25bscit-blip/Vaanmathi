import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/volunteer_entry.dart';
import '../models/volunteer_settings.dart';

class StorageService {
  static const String _entriesKey = 'hourvia_entries_v1';
  static const String _settingsKey = 'hourvia_settings_v1';

  Future<List<VolunteerEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_entriesKey);
    if (raw == null || raw.isEmpty) {
      final seeded = seedEntries();
      await saveEntries(seeded);
      return seeded;
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => VolunteerEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveEntries(List<VolunteerEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, encoded);
  }

  Future<VolunteerSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const VolunteerSettings();
    }
    return VolunteerSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(VolunteerSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  static List<VolunteerEntry> seedEntries() {
    final now = DateTime.now();
    return [
      VolunteerEntry(
        id: 'seed-1',
        title: 'Weekend Produce Packing',
        organization: 'Metro Food Pantry',
        category: VolunteerCategories.communityService,
        date: now.subtract(const Duration(days: 1)),
        hours: 3.5,
        supervisor: 'Maya Patel',
        notes: 'Sorted and boxed 140 family produce kits.',
        status: VolunteerStatus.verified,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      VolunteerEntry(
        id: 'seed-2',
        title: 'Riverside Park Cleanup',
        organization: 'Greenway Collective',
        category: VolunteerCategories.environment,
        date: now.subtract(const Duration(days: 4)),
        hours: 4.0,
        supervisor: 'Daniel Kim',
        notes: 'Cleared trail litter and planted 18 native saplings.',
        status: VolunteerStatus.verified,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      VolunteerEntry(
        id: 'seed-3',
        title: 'After-School Reading Buddy',
        organization: 'Oakridge Library',
        category: VolunteerCategories.education,
        date: now.subtract(const Duration(days: 7)),
        hours: 2.0,
        supervisor: 'Elena Morales',
        notes: 'Helped 3rd graders practice reading comprehension.',
        status: VolunteerStatus.pending,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      VolunteerEntry(
        id: 'seed-4',
        title: 'Community Health Screening Aid',
        organization: 'City Wellness Clinic',
        category: VolunteerCategories.healthcare,
        date: now.subtract(const Duration(days: 11)),
        hours: 2.5,
        supervisor: 'Robert Chen',
        notes: 'Welcomed visitors and assisted with check-in forms.',
        status: VolunteerStatus.verified,
        createdAt: now.subtract(const Duration(days: 11)),
      ),
      VolunteerEntry(
        id: 'seed-5',
        title: 'Family Shelter Meal Support',
        organization: 'Hope Harbor Center',
        category: VolunteerCategories.socialWork,
        date: now.subtract(const Duration(days: 16)),
        hours: 3.0,
        supervisor: 'Hannah Brooks',
        notes: 'Served evening meals and organized care kits.',
        status: VolunteerStatus.pending,
        createdAt: now.subtract(const Duration(days: 16)),
      ),
    ];
  }
}
