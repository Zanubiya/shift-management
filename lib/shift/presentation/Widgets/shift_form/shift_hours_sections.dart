import 'package:flutter/material.dart';

import '../../utils/shift_forms_utils.dart';

class ShiftHoursSection extends StatelessWidget {
  final TextEditingController bufferLimitController;
  final TextEditingController workHoursController;
  final TextEditingController breakHoursController;
  final TextEditingController overtimeHoursController;
  final TextEditingController gracePeriodController;
  final TextEditingController bufferTimeController;

  const ShiftHoursSection({
    super.key,
    required this.bufferLimitController,
    required this.workHoursController,
    required this.breakHoursController,
    required this.overtimeHoursController,
    required this.gracePeriodController,
    required this.bufferTimeController,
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
                Icon(Icons.timer_outlined),
                SizedBox(width: 10),
                Text(
                  'Hours and Limits',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            _numberField(
              controller: bufferLimitController,
              label: 'Buffer Time Limit',
              suffix: 'minutes',
              required: true,
            ),
            const SizedBox(height: 18),
            _numberField(
              controller: workHoursController,
              label: 'Work Hours',
              suffix: 'hours',
            ),
            const SizedBox(height: 18),
            _numberField(
              controller: breakHoursController,
              label: 'Break Hours',
              suffix: 'hours',
            ),
            const SizedBox(height: 18),
            _numberField(
              controller: overtimeHoursController,
              label: 'Overtime Hours',
              suffix: 'hours',
            ),
            const SizedBox(height: 18),
            _numberField(
              controller: gracePeriodController,
              label: 'Grace Period',
              suffix: 'minutes',
            ),
            const SizedBox(height: 18),
            _numberField(
              controller: bufferTimeController,
              label: 'Buffer Time',
              suffix: 'minutes',
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String suffix,
    bool required = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        prefixIcon: const Icon(Icons.numbers),
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (required) {
          return ShiftFormUtils.validateRequiredNumber(
            value,
            label,
          );
        }

        return ShiftFormUtils.validateOptionalNumber(
          value,
          label,
        );
      },
    );
  }
}