import 'package:flutter/material.dart';

class ShiftFormActions extends StatelessWidget {
  final bool isSubmitting;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const ShiftFormActions({
    super.key,
    required this.isSubmitting,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isSubmitting ? null : onCancel,
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: isSubmitting ? null : onSave,
            icon: isSubmitting
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(Icons.save_outlined),
            label: Text(
              isSubmitting ? 'Saving...' : 'Save',
            ),
          ),
        ),
      ],
    );
  }
}