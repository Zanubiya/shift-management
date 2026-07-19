import 'package:flutter/material.dart';

class ShiftScheduleSection extends StatelessWidget {
  final List<String> days;
  final List<String> selectedDayOffs;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;

  final ValueChanged<String> onDayChanged;
  final VoidCallback onSelectStartTime;
  final VoidCallback onSelectEndTime;
  final VoidCallback onClearTime;

  const ShiftScheduleSection({
    super.key,
    required this.days,
    required this.selectedDayOffs,
    required this.startTime,
    required this.endTime,
    required this.onDayChanged,
    required this.onSelectStartTime,
    required this.onSelectEndTime,
    required this.onClearTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.calendar_month_outlined),
                SizedBox(width: 10),
                Text(
                  'Shift Schedule',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            const Text(
              'Day Offs *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: days.map((day) {
                final selected =
                selectedDayOffs.contains(day);

                return FilterChip(
                  label: Text(day),
                  selected: selected,
                  onSelected: (_) => onDayChanged(day),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Shift Time',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _timeField(
                    context,
                    label: 'Start time',
                    time: startTime,
                    onTap: onSelectStartTime,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _timeField(
                    context,
                    label: 'End time',
                    time: endTime,
                    onTap: onSelectEndTime,
                  ),
                ),
              ],
            ),
            if (startTime != null || endTime != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onClearTime,
                  icon: const Icon(Icons.close),
                  label: const Text('Clear time'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _timeField(
      BuildContext context, {
        required String label,
        required TimeOfDay? time,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.access_time),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          time?.format(context) ?? label,
        ),
      ),
    );
  }
}