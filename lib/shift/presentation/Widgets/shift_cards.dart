import 'package:flutter/material.dart';
import 'package:shift_management_project/shift/presentation/Widgets/status_badges.dart';

import '../../data/domain/models/shift_models.dart';



class ShiftCard extends StatelessWidget {
  final ShiftModel shift;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ShiftCard({
    super.key,
    required this.shift,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Row(
              children: [

                CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(
                    int.parse(
                      shift.color.replaceFirst('#', '0xff'),
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                        shift.shiftName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        shift.id,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                StatusBadge(
                  isActive: shift.isActive,
                )
              ],
            ),

            const Divider(height: 30),

            _item(
              "Shift Type",
              shift.shiftType,
            ),

            _item(
              "Day Off",
              shift.dayOffs.join(", "),
            ),

            _item(
              "Buffer Limit",
              "${shift.bufferTimeLimit} mins",
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit"),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete),
                    label: const Text("Delete"),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _item(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}