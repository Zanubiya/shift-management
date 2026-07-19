

import 'package:equatable/equatable.dart';

import '../../../data/domain/models/shift_models.dart';

abstract class ShiftFormEvent extends Equatable {
  const ShiftFormEvent();

  @override
  List<Object?> get props => [];
}

/// Opens an empty form for creating a new shift.
class InitializeCreateShift extends ShiftFormEvent {
  const InitializeCreateShift();
}

/// Opens the form with an existing shift for editing.
class InitializeEditShift extends ShiftFormEvent {
  final ShiftModel shift;

  const InitializeEditShift(this.shift);

  @override
  List<Object?> get props => [shift];
}

/// Saves a new shift or updates an existing shift.
class SubmitShiftForm extends ShiftFormEvent {
  final ShiftModel shift;

  const SubmitShiftForm(this.shift);

  @override
  List<Object?> get props => [shift];
}

/// Clears the form state.
class ResetShiftForm extends ShiftFormEvent {
  const ResetShiftForm();
}