import 'package:equatable/equatable.dart';

import '../../../data/domain/models/shift_models.dart';




enum ShiftListStatus {
  initial,
  loading,
  success,
  failure,
  deleting,
}

class ShiftListState extends Equatable {
  final ShiftListStatus status;
  final List<ShiftModel> shifts;

  final int currentPage;
  final int totalPages;
  final int totalShifts;
  final int pageSize;

  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;

  const ShiftListState({
    this.status = ShiftListStatus.initial,
    this.shifts = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalShifts = 0,
    this.pageSize = 10,
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
  });

  bool get isFirstPage => currentPage <= 1;

  bool get isLastPage => currentPage >= totalPages;

  bool get hasShifts => shifts.isNotEmpty;

  ShiftListState copyWith({
    ShiftListStatus? status,
    List<ShiftModel>? shifts,
    int? currentPage,
    int? totalPages,
    int? totalShifts,
    int? pageSize,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
  }) {
    return ShiftListState(
      status: status ?? this.status,
      shifts: shifts ?? this.shifts,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalShifts: totalShifts ?? this.totalShifts,
      pageSize: pageSize ?? this.pageSize,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      successMessage: clearSuccessMessage
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    shifts,
    currentPage,
    totalPages,
    totalShifts,
    pageSize,
    searchQuery,
    errorMessage,
    successMessage,
  ];
}