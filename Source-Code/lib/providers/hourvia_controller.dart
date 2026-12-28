import 'package:flutter/foundation.dart';
import '../models/volunteer_entry.dart';
import '../models/volunteer_settings.dart';
import '../services/storage_service.dart';

class HourviaController extends ChangeNotifier {
  final StorageService _storage;

  List<VolunteerEntry> _entries = [];
  VolunteerSettings _settings = const VolunteerSettings();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  DateTime? _selectedDate;
  bool _loaded = false;

  HourviaController({StorageService? storage})
      : _storage = storage ?? StorageService();

  bool get isLoaded => _loaded;
  List<VolunteerEntry> get entries => List.unmodifiable(_entries);
  VolunteerSettings get settings => _settings;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  DateTime? get selectedDate => _selectedDate;

  Future<void> init() async {
    _settings = await _storage.loadSettings();
    _entries = await _storage.loadEntries();
    _sortEntries();
    _loaded = true;
    notifyListeners();
  }

  void _sortEntries() {
    _entries.sort((a, b) => b.date.compareTo(a.date));
  }

  List<VolunteerEntry> get filteredEntries {
    final q = _searchQuery.trim().toLowerCase();
    return _entries.where((entry) {
      final matchesCategory =
          _selectedCategory == 'All' || entry.category == _selectedCategory;
      final matchesStatus = _selectedStatus == 'All' ||
          entry.status.name.toLowerCase() == _selectedStatus.toLowerCase();
      final matchesDate = _selectedDate == null ||
          (entry.date.year == _selectedDate!.year &&
              entry.date.month == _selectedDate!.month &&
              entry.date.day == _selectedDate!.day);
      final dateIso =
          '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}';
      final matchesQuery = q.isEmpty ||
          entry.title.toLowerCase().contains(q) ||
          entry.organization.toLowerCase().contains(q) ||
          entry.category.toLowerCase().contains(q) ||
          dateIso.contains(q) ||
          entry.notes.toLowerCase().contains(q);
      return matchesCategory && matchesStatus && matchesDate && matchesQuery;
    }).toList();
  }

  double get totalHours => _entries.fold(0, (sum, e) => sum + e.hours);

  double get verifiedHours => _entries
      .where((e) => e.status == VolunteerStatus.verified)
      .fold(0, (sum, e) => sum + e.hours);

  double get currentWeekHours {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));
    return _entries
        .where((e) => !e.date.isBefore(monday) && e.date.isBefore(nextMonday))
        .fold(0, (sum, e) => sum + e.hours);
  }

  double get currentMonthHours {
    final now = DateTime.now();
    return _entries
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0, (sum, e) => sum + e.hours);
  }

  double get currentYearHours {
    final now = DateTime.now();
    return _entries
        .where((e) => e.date.year == now.year)
        .fold(0, (sum, e) => sum + e.hours);
  }

  int get uniqueOrganizations =>
      _entries.map((e) => e.organization.trim().toLowerCase()).toSet().length;

  int get completedActivitiesCount =>
      _entries.where((e) => e.status == VolunteerStatus.verified).length;

  int get pendingActivitiesCount =>
      _entries.where((e) => e.status == VolunteerStatus.pending).length;

  Map<String, double> get hoursByCategory {
    final map = <String, double>{};
    for (final entry in _entries) {
      map[entry.category] = (map[entry.category] ?? 0) + entry.hours;
    }
    return map;
  }

  Map<String, double> get hoursByOrganization {
    final map = <String, double>{};
    for (final entry in _entries) {
      map[entry.organization] = (map[entry.organization] ?? 0) + entry.hours;
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  /// Total volunteer hours grouped by YYYY-MM (newest first).
  Map<String, double> get monthlyReport {
    final map = <String, double>{};
    for (final entry in _entries) {
      final key =
          '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + entry.hours;
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return Map.fromEntries(sorted);
  }

  /// Volunteer entries grouped by start of week (Monday, YYYY-MM-DD, newest first).
  Map<DateTime, List<VolunteerEntry>> get weeklyReport {
    final map = <DateTime, List<VolunteerEntry>>{};
    for (final entry in _entries) {
      final monday = DateTime(entry.date.year, entry.date.month, entry.date.day)
          .subtract(Duration(days: entry.date.weekday - 1));
      map.putIfAbsent(monday, () => []).add(entry);
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return Map.fromEntries(sorted);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSelectedDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedStatus = 'All';
    _selectedDate = null;
    notifyListeners();
  }

  Future<void> addEntry(VolunteerEntry entry) async {
    _entries.add(entry);
    _sortEntries();
    await _storage.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> updateEntry(VolunteerEntry updated) async {
    final idx = _entries.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    _entries[idx] = updated;
    _sortEntries();
    await _storage.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _storage.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> toggleStatus(String id) async {
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final current = _entries[idx];
    _entries[idx] = current.copyWith(
      status: current.status == VolunteerStatus.verified
          ? VolunteerStatus.pending
          : VolunteerStatus.verified,
    );
    await _storage.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> updateSettings(VolunteerSettings next) async {
    _settings = next;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> resetSampleData() async {
    _entries = StorageService.seedEntries();
    _sortEntries();
    await _storage.saveEntries(_entries);
    notifyListeners();
  }

  String toCsv() {
    final buf = StringBuffer(
      'Date,Title,Organization,Category,Hours,Status,Supervisor,Notes\n',
    );
    String esc(String v) => '"${v.replaceAll('"', '""')}"';
    for (final e in _entries) {
      final d = '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}';
      buf.writeln(
        '$d,${esc(e.title)},${esc(e.organization)},${esc(e.category)},${e.hours},${e.status.name},${esc(e.supervisor)},${esc(e.notes)}',
      );
    }
    return buf.toString();
  }
}
