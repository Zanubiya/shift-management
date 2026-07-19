import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/domain/models/shift_models.dart';
import '../bloc/shift_form/shift_forms_bloc.dart';
import '../bloc/shift_form/shift_forms_event.dart';
import '../bloc/shift_list/shift_list_states.dart';
import '../bloc/shift_list/shift_lists_bloc.dart';
import '../bloc/shift_list/shift_lists_event.dart';
import '../screen/shift_forms_screen.dart';
import '../widgets/delete_confirmation_dialog.dart';
import '../widgets/shift_list_tables.dart';

class ShiftListScreen extends StatefulWidget {
  const ShiftListScreen({super.key});

  @override
  State<ShiftListScreen> createState() =>
      _ShiftListScreenState();
}

class _ShiftListScreenState extends State<ShiftListScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 500),
          () {
        if (!mounted) return;

        context.read<ShiftListBloc>().add(
          SearchShifts(value),
        );
      },
    );
  }

  Future<void> _deleteShift(
      ShiftModel shift,
      ) async {
    final delete = await DeleteConfirmationDialog.show(
      context: context,
      shiftName: shift.shiftName,
    );

    if (!mounted || !delete) return;

    context.read<ShiftListBloc>().add(
      DeleteShift(shift.id),
    );
  }

  Future<void> _editShift(
      ShiftModel shift,
      ) async {
    context.read<ShiftFormBloc>().add(
      InitializeEditShift(shift),
    );

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ShiftFormScreen(),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      context.read<ShiftListBloc>().add(
        const RefreshShifts(),
      );
    }
  }

  Future<void> _createShift() async {
    context.read<ShiftFormBloc>().add(
      const InitializeCreateShift(),
    );

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ShiftFormScreen(),
      ),
    );

    if (!mounted) return;

    if (saved == true) {
      context.read<ShiftListBloc>().add(
        const RefreshShifts(),
      );
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();

    setState(() {});

    context.read<ShiftListBloc>().add(
      const SearchShifts(''),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShiftListBloc, ShiftListState>(
      listenWhen: (previous, current) {
        return previous.errorMessage != current.errorMessage ||
            previous.successMessage != current.successMessage;
      },
      listener: (context, state) {
        if (state.errorMessage != null &&
            state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                backgroundColor: Colors.red,
                content: Text(state.errorMessage!),
              ),
            );
        }

        if (state.successMessage != null &&
            state.successMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                backgroundColor: Colors.green,
                content: Text(state.successMessage!),
              ),
            );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xffF5F7FB),

          appBar: AppBar(
            title: const Text(
              'Shift Management',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
          ),

          body: Column(
            children: [
              _buildSearchBox(state),
              Expanded(
                child: _buildShiftContent(state),
              ),
            ],
          ),

          bottomNavigationBar: _buildBottomBar(state),
        );
      },
    );
  }

  Widget _buildBottomBar(ShiftListState state) {
    final bool isLoading =
        state.status == ShiftListStatus.loading ||
            state.status == ShiftListStatus.deleting;

    final bool canGoPrevious =
        state.currentPage > 1 && !isLoading;

    final bool canGoNext =
        state.currentPage < state.totalPages && !isLoading;

    final int startEntry = state.totalShifts == 0
        ? 0
        : ((state.currentPage - 1) * state.pageSize) + 1;

    final int endEntry = state.totalShifts == 0
        ? 0
        : math.min(
      state.currentPage * state.pageSize,
      state.totalShifts,
    );

    final int displayedTotalPages =
    state.totalPages < 1 ? 1 : state.totalPages;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Showing $startEntry-$endEntry '
                  'of ${state.totalShifts} shifts',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: canGoPrevious
                          ? () {
                        context
                            .read<ShiftListBloc>()
                            .add(
                          const PreviousShiftPage(),
                        );
                      }
                          : null,
                      icon: const Icon(
                        Icons.chevron_left,
                        size: 19,
                      ),
                      label: const Text('Previous'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Container(
                  height: 44,
                  constraints: const BoxConstraints(
                    minWidth: 82,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.currentPage}'
                        ' / $displayedTotalPages',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: canGoNext
                          ? () {
                        context
                            .read<ShiftListBloc>()
                            .add(
                          const NextShiftPage(),
                        );
                      }
                          : null,
                      icon: const Icon(
                        Icons.chevron_right,
                        size: 19,
                      ),
                      label: const Text('Next'),
                      iconAlignment: IconAlignment.end,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: isLoading ? null : _createShift,
                icon: const Icon(Icons.add),
                label: const Text(
                  'Create Shift',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox(ShiftListState state) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shift List',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            '${state.totalShifts} shift'
                '${state.totalShifts == 1 ? '' : 's'} found',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {});
              _search(value);
            },
            decoration: InputDecoration(
              hintText: 'Search by Shift Name or ID',
              prefixIcon: const Icon(Icons.search),
              suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                onPressed: _clearSearch,
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
              )
                  : null,
              filled: true,
              fillColor: const Color(0xffF5F7FB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftContent(
      ShiftListState state,
      ) {
    if (state.status == ShiftListStatus.loading &&
        state.shifts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (state.status == ShiftListStatus.failure &&
        state.shifts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<ShiftListBloc>().add(
            const RefreshShifts(),
          );
        },
        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 100),

            Icon(
              Icons.error_outline,
              color: Colors.red.shade300,
              size: 65,
            ),

            const SizedBox(height: 15),

            Text(
              state.errorMessage ??
                  'Something went wrong',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 15),

            Center(
              child: FilledButton.icon(
                onPressed: () {
                  context.read<ShiftListBloc>().add(
                    const LoadShifts(),
                  );
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ),
          ],
        ),
      );
    }

    if (state.shifts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<ShiftListBloc>().add(
            const RefreshShifts(),
          );
        },
        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 100),

            Icon(
              Icons.schedule_outlined,
              color: Colors.grey.shade400,
              size: 70,
            ),

            const SizedBox(height: 16),

            const Text(
              'No shifts found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              state.searchQuery.isNotEmpty
                  ? 'Try another search word'
                  : 'Create your first shift',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () async {
            context.read<ShiftListBloc>().add(
              const RefreshShifts(),
            );
          },
          child: ShiftDataTable(
            shifts: state.shifts,
            onEdit: _editShift,
            onDelete: _deleteShift,
          ),
        ),

        if (state.status == ShiftListStatus.loading ||
            state.status == ShiftListStatus.deleting)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(
                alpha: 0.08,
              ),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
      ],
    );
  }
}