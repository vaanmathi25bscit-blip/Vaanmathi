import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/volunteer_entry.dart';

class EntryFormSheet extends StatefulWidget {
  final VolunteerEntry? existing;
  final Future<void> Function(VolunteerEntry entry) onSave;
  final Future<void> Function()? onDelete;

  const EntryFormSheet({
    super.key,
    this.existing,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<EntryFormSheet> createState() => _EntryFormSheetState();
}

class _EntryFormSheetState extends State<EntryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _orgCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _hoursCtrl;
  late final TextEditingController _supervisorCtrl;
  late final TextEditingController _notesCtrl;
  late String _category;
  late DateTime _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  late VolunteerStatus _status;

  TimeOfDay? _parseTime(String raw) {
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatTime(TimeOfDay? t) {
    if (t == null) return '';
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  void _recalcHours() {
    if (_startTime == null || _endTime == null) return;
    final startMins = _startTime!.hour * 60 + _startTime!.minute;
    final endMins = _endTime!.hour * 60 + _endTime!.minute;
    var diff = endMins - startMins;
    if (diff < 0) diff += 24 * 60;
    if (diff > 0) {
      final hrs = (diff / 60).toStringAsFixed(2);
      _hoursCtrl.text = hrs.replaceFirst(RegExp(r'\.?0+$'), '');
    }
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _orgCtrl = TextEditingController(text: e?.organization ?? '');
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _hoursCtrl = TextEditingController(text: e != null ? e.hours.toString() : '');
    _supervisorCtrl = TextEditingController(text: e?.supervisor ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _category = e?.category ?? VolunteerCategories.education;
    _date = e?.date ?? DateTime.now();
    _startTime = e != null ? _parseTime(e.startTime) : null;
    _endTime = e != null ? _parseTime(e.endTime) : null;
    _status = e?.status ?? VolunteerStatus.pending;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _orgCtrl.dispose();
    _locationCtrl.dispose();
    _hoursCtrl.dispose();
    _supervisorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final entry = VolunteerEntry(
      id: widget.existing?.id ??
          'hv-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      organization: _orgCtrl.text.trim(),
      category: _category,
      date: _date,
      startTime: _formatTime(_startTime),
      endTime: _formatTime(_endTime),
      hours: double.parse(_hoursCtrl.text.trim()),
      location: _locationCtrl.text.trim(),
      supervisor: _supervisorCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      status: _status,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    await widget.onSave(entry);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing == null
                        ? 'Log Volunteer Hours'
                        : 'Edit Activity',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  if (widget.onDelete != null)
                    IconButton(
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Activity?'),
                            content: Text(
                              'Are you sure you want to delete "${widget.existing?.title ?? 'this record'}"? This action cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Theme.of(ctx).colorScheme.error,
                                ),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await widget.onDelete!();
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: Theme.of(context).colorScheme.error,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Activity Name',
                  prefixIcon: Icon(Icons.event_note_rounded),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _orgCtrl,
                decoration: const InputDecoration(
                  labelText: 'Organization Name',
                  prefixIcon: Icon(Icons.apartment_rounded),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g. Downtown Community Center',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: VolunteerCategories.all
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      controller: _hoursCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Hours'),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0 || parsed > 24) {
                          return '0.5–24';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _startTime ?? const TimeOfDay(hour: 9, minute: 0),
                        );
                        if (picked != null) {
                          setState(() {
                            _startTime = picked;
                            _recalcHours();
                          });
                        }
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(_startTime == null
                          ? 'Start Time'
                          : _startTime!.format(context)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _endTime ?? const TimeOfDay(hour: 12, minute: 0),
                        );
                        if (picked != null) {
                          setState(() {
                            _endTime = picked;
                            _recalcHours();
                          });
                        }
                      },
                      icon: const Icon(Icons.stop_rounded, size: 18),
                      label: Text(_endTime == null
                          ? 'End Time'
                          : _endTime!.format(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(DateFormat('MMM d, y').format(_date)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: Text(
                      _status == VolunteerStatus.verified
                          ? 'Verified'
                          : 'Pending',
                    ),
                    selected: _status == VolunteerStatus.verified,
                    onSelected: (selected) => setState(() {
                      _status = selected
                          ? VolunteerStatus.verified
                          : VolunteerStatus.pending;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _supervisorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Organization Contact Details',
                  hintText: 'Phone, email, or supervisor name',
                  prefixIcon: Icon(Icons.contact_phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the volunteer activity and your role',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  widget.existing == null ? 'Save Activity' : 'Update Activity',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
