
import 'package:flutter/material.dart';

class ShiftPagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalShifts;
  final int pageSize;

  final bool isLoading;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ShiftPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalShifts,
    required this.pageSize,
    required this.onPrevious,
    required this.onNext,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFirstPage = currentPage <= 1;
    final bool isLastPage = currentPage >= totalPages;

    final int startItem = totalShifts == 0
        ? 0
        : ((currentPage - 1) * pageSize) + 1;

    final int calculatedEndItem = currentPage * pageSize;

    final int endItem = calculatedEndItem > totalShifts
        ? totalShifts
        : calculatedEndItem;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          16,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              totalShifts == 0
                  ? 'No shifts found'
                  : 'Showing $startItem-$endItem of $totalShifts shifts',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isFirstPage || isLoading
                        ? null
                        : onPrevious,
                    icon: const Icon(
                      Icons.chevron_left,
                    ),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Page $currentPage of $totalPages',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isLastPage || isLoading
                        ? null
                        : onNext,
                    icon: const Icon(
                      Icons.chevron_right,
                    ),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}