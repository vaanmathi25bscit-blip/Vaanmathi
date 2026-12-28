import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/hourvia_controller.dart';

class ProfileScreen extends StatelessWidget {
  final HourviaController controller;

  const ProfileScreen({super.key, required this.controller});

  Future<void> _editProfile(BuildContext context) async {
    final s = controller.settings;
    final nameCtrl = TextEditingController(text: s.volunteerName);
    final emailCtrl = TextEditingController(text: s.email);
    final phoneCtrl = TextEditingController(text: s.phone);
    final photoCtrl = TextEditingController(text: s.photoPath);
    final weeklyCtrl = TextEditingController(
      text: s.weeklyGoalHours.toStringAsFixed(0),
    );
    final monthlyCtrl = TextEditingController(
      text: s.monthlyGoalHours.toStringAsFixed(0),
    );
    final yearlyCtrl = TextEditingController(
      text: s.yearlyGoalHours.toStringAsFixed(0),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: photoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Profile Photo URL (optional)',
                  prefixIcon: Icon(Icons.photo_camera_outlined),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: weeklyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Weekly (hrs)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: monthlyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Monthly (hrs)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: yearlyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Yearly (hrs)'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.updateSettings(
                s.copyWith(
                  volunteerName: nameCtrl.text.trim().isEmpty
                      ? 'Community Volunteer'
                      : nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  photoPath: photoCtrl.text.trim(),
                  weeklyGoalHours:
                      double.tryParse(weeklyCtrl.text) ?? s.weeklyGoalHours,
                  monthlyGoalHours:
                      double.tryParse(monthlyCtrl.text) ?? s.monthlyGoalHours,
                  yearlyGoalHours:
                      double.tryParse(yearlyCtrl.text) ?? s.yearlyGoalHours,
                ),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    final scheme = Theme.of(context).colorScheme;
    final hasPhoto = s.photoPath.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: scheme.primary,
                        backgroundImage:
                            hasPhoto ? NetworkImage(s.photoPath) : null,
                        child: hasPhoto
                            ? null
                            : Text(
                                s.volunteerName.isNotEmpty
                                    ? s.volunteerName[0].toUpperCase()
                                    : 'H',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: InkWell(
                          onTap: () => _editProfile(context),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: scheme.secondary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(context).cardColor,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.volunteerName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.email.isEmpty ? 'No email set' : s.email,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  if (s.phone.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      s.phone,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => _editProfile(context),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit Profile'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: const Text('Dark Mode'),
                  value: s.darkMode,
                  onChanged: (value) => controller.updateSettings(
                    s.copyWith(darkMode: value),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_rounded),
                  title: const Text('Copy CSV Export'),
                  subtitle: const Text('Copy all volunteer logs to clipboard'),
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: controller.toCsv()),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('CSV volunteer log copied to clipboard.'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text('Reset Sample Data'),
                  subtitle: const Text('Restore default community entries'),
                  onTap: () async {
                    await controller.resetSampleData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sample volunteer entries restored.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
