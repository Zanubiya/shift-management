
import 'package:flutter/material.dart';

import '../../data/domain/models/shift_models.dart';

class ShiftDataTable extends StatelessWidget {
  final List<ShiftModel> shifts;
  final ValueChanged<ShiftModel> onEdit;
  final Future<void> Function(ShiftModel shift) onDelete;

  const ShiftDataTable({
    super.key,
    required this.shifts,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (shifts.isEmpty) {
      return const Center(
        child: Text('No shifts found'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        16,
        4,
        16,
        20,
      ),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: shifts.length,
      separatorBuilder: (_, __) {
        return const SizedBox(height: 14);
      },
      itemBuilder: (context, index) {
        final shift = shifts[index];

        return _ShiftCard(
          shift: shift,
          onEdit: () => onEdit(shift),
          onDelete: () => onDelete(shift),
        );
      },
    );
  }
}

class _ShiftCard extends StatelessWidget {
  final ShiftModel shift;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  const _ShiftCard({
    required this.shift,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final Color shiftColor = _colorFromHex(
      shift.color,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: shiftColor,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      shift.shiftName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      shift.id,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              _StatusBadge(
                isActive: shift.isActive,
              ),

              const SizedBox(width: 2),

              PopupMenuButton<_ShiftAction>(
                tooltip: 'More options',
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.black87,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                onSelected: (action) async {
                  if (action == _ShiftAction.edit) {
                    onEdit();
                  }

                  if (action == _ShiftAction.delete) {
                    await onDelete();
                  }
                },
                itemBuilder: (context) {
                  return const [
                    PopupMenuItem<_ShiftAction>(
                      value: _ShiftAction.edit,
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<_ShiftAction>(
                      value: _ShiftAction.delete,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.red,
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Delete',
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),

          const SizedBox(height: 14),

          Divider(
            height: 1,
            color: Colors.grey.shade300,
          ),

          const SizedBox(height: 14),

          _DetailRow(
            label: 'Shift Type',
            value: shift.shiftType,
          ),

          const SizedBox(height: 12),

          _DetailRow(
            label: 'Day Off',
            value: shift.dayOffs.isEmpty
                ? 'None'
                : shift.dayOffs.join(', '),
          ),

          const SizedBox(height: 12),

          _DetailRow(
            label: 'Buffer Limit',
            value:
            '${_formatNumber(shift.bufferTimeLimit)} mins',
          ),

          if (shift.startTime != null &&
              shift.endTime != null) ...[
            const SizedBox(height: 12),
            _DetailRow(
              label: 'Shift Time',
              value:
              '${_formatTime(context, shift.startTime!)}'
                  ' - '
                  '${_formatTime(context, shift.endTime!)}',
            ),
          ],

          if (shift.workHours != null) ...[
            const SizedBox(height: 12),
            _DetailRow(
              label: 'Work Hours',
              value:
              '${_formatNumber(shift.workHours!)} hours',
            ),
          ],
        ],
      ),
    );
  }

  Color _colorFromHex(String colorValue) {
    try {
      String value = colorValue
          .replaceAll('#', '')
          .replaceAll('0x', '');

      if (value.length == 6) {
        value = 'FF$value';
      }

      return Color(
        int.parse(value, radix: 16),
      );
    } catch (_) {
      return Colors.blue;
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(1);
  }

  String _formatTime(
      BuildContext context,
      DateTime dateTime,
      ) {
    return TimeOfDay.fromDateTime(
      dateTime,
    ).format(context);
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;

  const _StatusBadge({
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isActive
        ? const Color(0xffDCFCE7)
        : const Color(0xffFEE2E2);

    final Color textColor = isActive
        ? const Color(0xff16A34A)
        : const Color(0xffDC2626);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

enum _ShiftAction {
  edit,
  delete,
}