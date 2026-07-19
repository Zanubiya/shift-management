import 'package:equatable/equatable.dart';

abstract class ShiftListEvent extends Equatable {
  const ShiftListEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page of shifts.
class LoadShifts extends ShiftListEvent {
  const LoadShifts();
}

/// Searches shifts by shift name or ID.
class SearchShifts extends ShiftListEvent {
  final String query;

  const SearchShifts(this.query);

  @override
  List<Object?> get props => [query];
}

/// Opens the next pagination page.
class NextShiftPage extends ShiftListEvent {
  const NextShiftPage();
}

/// Opens the previous pagination page.
class PreviousShiftPage extends ShiftListEvent {
  const PreviousShiftPage();
}

/// Deletes a shift by its ID.
class DeleteShift extends ShiftListEvent {
  final String shiftId;

  const DeleteShift(this.shiftId);

  @override
  List<Object?> get props => [shiftId];
}

/// Reloads the current list.
class RefreshShifts extends ShiftListEvent {
  const RefreshShifts();
}