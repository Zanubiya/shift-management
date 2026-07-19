import 'package:equatable/equatable.dart';

import 'package:shift_management_project/shift/data/domain/models/shift_models.dart';

enum ShiftFormStatus {
  initial,
  submitting,
  success,
  failure,
}

class ShiftFormState extends Equatable {
  final ShiftFormStatus status;
  final bool isEditMode;
  final ShiftModel? initialShift;
  final String? successMessage;
  final String? errorMessage;

  const ShiftFormState({
    this.status = ShiftFormStatus.initial,
    this.isEditMode = false,
    this.initialShift,
    this.successMessage,
    this.errorMessage,
  });

  ShiftFormState copyWith({
    ShiftFormStatus? status,
    bool? isEditMode,
    ShiftModel? initialShift,
    String? successMessage,
    String? errorMessage,
  }) {
    return ShiftFormState(
      status: status ?? this.status,
      isEditMode: isEditMode ?? this.isEditMode,
      initialShift: initialShift ?? this.initialShift,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isEditMode,
    initialShift,
    successMessage,
    errorMessage,
  ];
}