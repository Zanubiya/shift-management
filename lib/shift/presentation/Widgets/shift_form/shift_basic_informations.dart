import 'package:flutter/material.dart';

class ShiftBasicInformation extends StatelessWidget {
  final TextEditingController shiftNameController;
  final String selectedShiftType;
  final Color? selectedColor;
  final bool isActive;
  final List<Color> availableColors;

  final ValueChanged<String> onShiftTypeChanged;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<bool> onActiveChanged;

  const ShiftBasicInformation({
    super.key,
    required this.shiftNameController,
    required this.selectedShiftType,
    required this.selectedColor,
    required this.isActive,
    required this.availableColors,
    required this.onShiftTypeChanged,
    required this.onColorChanged,
    required this.onActiveChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _sectionCard(
      context: context,
      title: 'Basic Information',
      icon: Icons.info_outline,
      children: [
        _label('Shift Name', required: true),
        TextFormField(
          controller: shiftNameController,
          textInputAction: TextInputAction.next,
          decoration: _decoration(
            hint: 'Example: Morning Shift',
            icon: Icons.badge_outlined,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Shift name is required';
            }

            if (value.trim().length < 2) {
              return 'Enter a valid shift name';
            }

            return null;
          },
        ),
        const SizedBox(height: 18),
        _label('Shift Type', required: true),
        DropdownButtonFormField<String>(
          initialValue: selectedShiftType,
          decoration: _decoration(
            hint: 'Select shift type',
            icon: Icons.schedule_outlined,
          ),
          items: const [
            DropdownMenuItem(
              value: 'Fixed',
              child: Text('Fixed'),
            ),
            DropdownMenuItem(
              value: 'Flexible',
              child: Text('Flexible'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              onShiftTypeChanged(value);
            }
          },
        ),
        const SizedBox(height: 18),
        _label('Color', required: true),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: availableColors.map((color) {
            final selected =
                selectedColor?.toARGB32() ==
                    color.toARGB32();

            return InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => onColorChanged(color),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? Colors.black
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? const Icon(
                  Icons.check,
                  color: Colors.white,
                )
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Active',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            isActive
                ? 'This shift is active'
                : 'This shift is inactive',
          ),
          value: isActive,
          onChanged: onActiveChanged,
        ),
      ],
    );
  }

  Widget _label(
      String text, {
        bool required = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        required ? '$text *' : text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: required ? Colors.black : Colors.black87,
        ),
      ),
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: const Color(0xffF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _sectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context)
                      .colorScheme
                      .primary,
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            ...children,
          ],
        ),
      ),
    );
  }
}