

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_form/shift_forms_event.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_form/shift_forms_state.dart';

import '../../../data/domain/repositories/shift_repositorys.dart';

class ShiftFormBloc extends Bloc<ShiftFormEvent, ShiftFormState> {
  final ShiftRepository repository;

  ShiftFormBloc({
    required this.repository,
  }) : super(const ShiftFormState()) {
    on<InitializeCreateShift>(_onInitializeCreateShift);
    on<InitializeEditShift>(_onInitializeEditShift);
    on<SubmitShiftForm>(_onSubmitShiftForm);
    on<ResetShiftForm>(_onResetShiftForm);
  }

  void _onInitializeCreateShift(
      InitializeCreateShift event,
      Emitter<ShiftFormState> emit,
      ) {
    emit(
      const ShiftFormState(
        status: ShiftFormStatus.initial,
        isEditMode: false,
      ),
    );
  }

  void _onInitializeEditShift(
      InitializeEditShift event,
      Emitter<ShiftFormState> emit,
      ) {
    emit(
      ShiftFormState(
        status: ShiftFormStatus.initial,
        isEditMode: true,
        initialShift: event.shift,
      ),
    );
  }

  Future<void> _onSubmitShiftForm(
      SubmitShiftForm event,
      Emitter<ShiftFormState> emit,
      ) async {
    emit(
      state.copyWith(
        status: ShiftFormStatus.submitting,
      ),
    );

    try {
      if (state.isEditMode) {
        await repository.updateShift(event.shift);
      } else {
        await repository.addShift(event.shift);
      }

      emit(
        state.copyWith(
          status: ShiftFormStatus.success,
          initialShift: event.shift,
          successMessage: state.isEditMode
              ? 'Shift updated successfully'
              : 'Shift created successfully',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ShiftFormStatus.failure,
          errorMessage: error
              .toString()
              .replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  void _onResetShiftForm(
      ResetShiftForm event,
      Emitter<ShiftFormState> emit,
      ) {
    emit(const ShiftFormState());
  }
}