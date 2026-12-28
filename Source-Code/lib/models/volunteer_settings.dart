class VolunteerSettings {
  final String volunteerName;
  final String email;
  final String phone;
  final String photoPath;
  final double weeklyGoalHours;
  final double monthlyGoalHours;
  final double yearlyGoalHours;
  final bool darkMode;

  const VolunteerSettings({
    this.volunteerName = 'Community Volunteer',
    this.email = 'volunteer@hourvia.local',
    this.phone = '',
    this.photoPath = '',
    this.weeklyGoalHours = 5,
    this.monthlyGoalHours = 20,
    this.yearlyGoalHours = 120,
    this.darkMode = false,
  });

  VolunteerSettings copyWith({
    String? volunteerName,
    String? email,
    String? phone,
    String? photoPath,
    double? weeklyGoalHours,
    double? monthlyGoalHours,
    double? yearlyGoalHours,
    bool? darkMode,
  }) {
    return VolunteerSettings(
      volunteerName: volunteerName ?? this.volunteerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoPath: photoPath ?? this.photoPath,
      weeklyGoalHours: weeklyGoalHours ?? this.weeklyGoalHours,
      monthlyGoalHours: monthlyGoalHours ?? this.monthlyGoalHours,
      yearlyGoalHours: yearlyGoalHours ?? this.yearlyGoalHours,
      darkMode: darkMode ?? this.darkMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'volunteerName': volunteerName,
        'email': email,
        'phone': phone,
        'photoPath': photoPath,
        'weeklyGoalHours': weeklyGoalHours,
        'monthlyGoalHours': monthlyGoalHours,
        'yearlyGoalHours': yearlyGoalHours,
        'darkMode': darkMode,
      };

  factory VolunteerSettings.fromJson(Map<String, dynamic> json) =>
      VolunteerSettings(
        volunteerName: (json['volunteerName'] as String?) ?? 'Community Volunteer',
        email: (json['email'] as String?) ?? 'volunteer@hourvia.local',
        phone: (json['phone'] as String?) ?? '',
        photoPath: (json['photoPath'] as String?) ?? '',
        weeklyGoalHours: (json['weeklyGoalHours'] as num?)?.toDouble() ?? 5,
        monthlyGoalHours: (json['monthlyGoalHours'] as num?)?.toDouble() ?? 20,
        yearlyGoalHours: (json['yearlyGoalHours'] as num?)?.toDouble() ?? 120,
        darkMode: (json['darkMode'] as bool?) ?? false,
      );
}
