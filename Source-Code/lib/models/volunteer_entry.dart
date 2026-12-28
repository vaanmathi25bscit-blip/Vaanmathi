enum VolunteerStatus { pending, verified }

class VolunteerCategories {
  static const String education = 'Education';
  static const String environment = 'Environment';
  static const String healthcare = 'Healthcare';
  static const String communityService = 'Community Service';
  static const String socialWork = 'Social Work';

  static const List<String> all = [
    education,
    environment,
    healthcare,
    communityService,
    socialWork,
  ];
}

class VolunteerEntry {
  final String id;
  final String title;
  final String organization;
  final String category;
  final DateTime date;
  final String startTime;
  final String endTime;
  final double hours;
  final String location;
  final String supervisor;
  final String notes;
  final VolunteerStatus status;
  final DateTime createdAt;

  const VolunteerEntry({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.date,
    this.startTime = '',
    this.endTime = '',
    required this.hours,
    this.location = '',
    this.supervisor = '',
    this.notes = '',
    this.status = VolunteerStatus.pending,
    required this.createdAt,
  });

  VolunteerEntry copyWith({
    String? id,
    String? title,
    String? organization,
    String? category,
    DateTime? date,
    String? startTime,
    String? endTime,
    double? hours,
    String? location,
    String? supervisor,
    String? notes,
    VolunteerStatus? status,
    DateTime? createdAt,
  }) {
    return VolunteerEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      category: category ?? this.category,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hours: hours ?? this.hours,
      location: location ?? this.location,
      supervisor: supervisor ?? this.supervisor,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'organization': organization,
        'category': category,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'endTime': endTime,
        'hours': hours,
        'location': location,
        'supervisor': supervisor,
        'notes': notes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory VolunteerEntry.fromJson(Map<String, dynamic> json) => VolunteerEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        organization: json['organization'] as String,
        category: json['category'] as String,
        date: DateTime.parse(json['date'] as String),
        startTime: (json['startTime'] as String?) ?? '',
        endTime: (json['endTime'] as String?) ?? '',
        hours: (json['hours'] as num).toDouble(),
        location: (json['location'] as String?) ?? '',
        supervisor: (json['supervisor'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
        status: (json['status'] as String?) == VolunteerStatus.verified.name
            ? VolunteerStatus.verified
            : VolunteerStatus.pending,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
