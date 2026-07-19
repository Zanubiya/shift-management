
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_list/shift_lists_event.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_list/shift_list_states.dart';
import '../../../data/domain/repositories/shift_repositorys.dart';

class ShiftListBloc extends Bloc<ShiftListEvent, ShiftListState> {
  final ShiftRepository repository;

  ShiftListBloc({
    required this.repository,
  }) : super(const ShiftListState()) {
    on<LoadShifts>(_onLoadShifts);
    on<SearchShifts>(_onSearchShifts);
    on<NextShiftPage>(_onNextShiftPage);
    on<PreviousShiftPage>(_onPreviousShiftPage);
    on<DeleteShift>(_onDeleteShift);
    on<RefreshShifts>(_onRefreshShifts);
  }

  Future<void> _onLoadShifts(
      LoadShifts event,
      Emitter<ShiftListState> emit,
      ) async {
    await _loadPage(
      emit: emit,
      page: 1,
      searchQuery: '',
    );
  }

  Future<void> _onSearchShifts(
      SearchShifts event,
      Emitter<ShiftListState> emit,
      ) async {
    final query = event.query.trim();

    // Every new search starts from page 1.
    await _loadPage(
      emit: emit,
      page: 1,
      searchQuery: query,
    );
  }

  Future<void> _onNextShiftPage(
      NextShiftPage event,
      Emitter<ShiftListState> emit,
      ) async {
    if (state.isLastPage) {
      return;
    }

    await _loadPage(
      emit: emit,
      page: state.currentPage + 1,
      searchQuery: state.searchQuery,
    );
  }

  Future<void> _onPreviousShiftPage(
      PreviousShiftPage event,
      Emitter<ShiftListState> emit,
      ) async {
    if (state.isFirstPage) {
      return;
    }

    await _loadPage(
      emit: emit,
      page: state.currentPage - 1,
      searchQuery: state.searchQuery,
    );
  }

  Future<void> _onDeleteShift(
      DeleteShift event,
      Emitter<ShiftListState> emit,
      ) async {
    try {
      emit(
        state.copyWith(
          status: ShiftListStatus.deleting,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );

      await repository.deleteShift(event.shiftId);

      final remainingCount = await repository.getShiftCount(
        searchQuery: state.searchQuery,
      );

      final calculatedTotalPages = _calculateTotalPages(
        totalItems: remainingCount,
        pageSize: state.pageSize,
      );

      // When the last item on a page is deleted,
      // return to the previous available page.
      final validPage = state.currentPage > calculatedTotalPages
          ? calculatedTotalPages
          : state.currentPage;

      await _loadPage(
        emit: emit,
        page: validPage,
        searchQuery: state.searchQuery,
        successMessage: 'Shift deleted successfully',
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ShiftListStatus.failure,
          errorMessage: _getErrorMessage(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  Future<void> _onRefreshShifts(
      RefreshShifts event,
      Emitter<ShiftListState> emit,
      ) async {
    await _loadPage(
      emit: emit,
      page: state.currentPage,
      searchQuery: state.searchQuery,
    );
  }

  Future<void> _loadPage({
    required Emitter<ShiftListState> emit,
    required int page,
    required String searchQuery,
    String? successMessage,
  }) async {
    try {
      emit(
        state.copyWith(
          status: ShiftListStatus.loading,
          searchQuery: searchQuery,
          clearErrorMessage: true,
          clearSuccessMessage: successMessage == null,
        ),
      );

      final totalCount = await repository.getShiftCount(
        searchQuery: searchQuery,
      );

      final totalPages = _calculateTotalPages(
        totalItems: totalCount,
        pageSize: state.pageSize,
      );

      final safePage = page.clamp(1, totalPages);

      final shifts = await repository.getPaginatedShifts(
        page: safePage,
        pageSize: state.pageSize,
        searchQuery: searchQuery,
      );

      emit(
        state.copyWith(
          status: ShiftListStatus.success,
          shifts: shifts,
          currentPage: safePage,
          totalPages: totalPages,
          totalShifts: totalCount,
          searchQuery: searchQuery,
          successMessage: successMessage,
          clearErrorMessage: true,
          clearSuccessMessage: successMessage == null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ShiftListStatus.failure,
          shifts: const [],
          errorMessage: _getErrorMessage(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  int _calculateTotalPages({
    required int totalItems,
    required int pageSize,
  }) {
    if (totalItems == 0) {
      return 1;
    }

    return (totalItems / pageSize).ceil();
  }

  String _getErrorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}