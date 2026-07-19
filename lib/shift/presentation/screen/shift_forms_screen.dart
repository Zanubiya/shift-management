import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/domain/models/shift_models.dart';
import '../Widgets/shift_form/shift_basic_informations.dart';
import '../Widgets/shift_form/shift_form_action.dart';
import '../Widgets/shift_form/shift_hours_sections.dart';
import '../Widgets/shift_form/shift_schedule_sections.dart';
import '../bloc/shift_form/shift_forms_bloc.dart';
import '../bloc/shift_form/shift_forms_event.dart';
import '../bloc/shift_form/shift_forms_state.dart';
import '../utils/shift_forms_utils.dart';

class ShiftFormScreen extends StatefulWidget {
  const ShiftFormScreen({super.key});

  @override
  State<ShiftFormScreen> createState() =>
      _ShiftFormScreenState();
}

class _ShiftFormScreenState extends State<ShiftFormScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final TextEditingController _shiftNameController =
  TextEditingController();

  final TextEditingController _bufferLimitController =
  TextEditingController();

  final TextEditingController _workHoursController =
  TextEditingController();

  final TextEditingController _breakHoursController =
  TextEditingController();

  final TextEditingController _overtimeHoursController =
  TextEditingController();

  final TextEditingController _gracePeriodController =
  TextEditingController();

  final TextEditingController _bufferTimeController =
  TextEditingController();

  final List<String> _days = const [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  final List<Color> _colors = const [
    Color(0xff2563EB),
    Color(0xff7C3AED),
    Color(0xffDB2777),
    Color(0xffDC2626),
    Color(0xffEA580C),
    Color(0xff16A34A),
  ];

  final List<String> _selectedDayOffs = [];

  String _shiftType = 'Fixed';

  Color? _selectedColor;

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  bool _isActive = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      _loadEditData();
      _initialized = true;
    }
  }

  void _loadEditData() {
    final ShiftFormState state =
        context.read<ShiftFormBloc>().state;

    final ShiftModel? shift = state.initialShift;

    if (!state.isEditMode || shift == null) {
      return;
    }

    _shiftNameController.text = shift.shiftName;

    _bufferLimitController.text =
        ShiftFormUtils.formatNumber(
          shift.bufferTimeLimit,
        );

    _breakHoursController.text =
        ShiftFormUtils.formatNumber(
          shift.breakHours,
        );

    _overtimeHoursController.text =
        ShiftFormUtils.formatNumber(
          shift.overtimeHours,
        );

    _gracePeriodController.text =
        ShiftFormUtils.formatNumber(
          shift.gracePeriod,
        );

    _bufferTimeController.text =
        ShiftFormUtils.formatNumber(
          shift.bufferTime,
        );

    _shiftType = shift.shiftType;
    _isActive = shift.isActive;

    _selectedColor = ShiftFormUtils.colorFromHex(
      shift.color,
    );

    _selectedDayOffs
      ..clear()
      ..addAll(shift.dayOffs);

    if (shift.startTime != null) {
      _startTime = TimeOfDay.fromDateTime(
        shift.startTime!,
      );
    }

    if (shift.endTime != null) {
      _endTime = TimeOfDay.fromDateTime(
        shift.endTime!,
      );
    }

    // Use the already saved work hours when editing.
    if (shift.workHours != null) {
      _workHoursController.text =
          ShiftFormUtils.formatNumber(
            shift.workHours,
          );
    } else {
      _calculateWorkHours();
    }
  }

  /// Automatically calculates the time difference between
  /// the selected start and end times.
  ///
  /// Examples:
  /// 9:00 AM to 6:00 PM = 9 hours
  /// 10:00 PM to 6:00 AM = 8 hours
  void _calculateWorkHours() {
    if (_startTime == null || _endTime == null) {
      _workHoursController.clear();
      return;
    }

    final DateTime today = DateTime.now();

    final DateTime startDateTime = DateTime(
      today.year,
      today.month,
      today.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    DateTime endDateTime = DateTime(
      today.year,
      today.month,
      today.day,
      _endTime!.hour,
      _endTime!.minute,
    );

    // Overnight shift:
    // Example: 10:00 PM to 6:00 AM.
    if (endDateTime.isBefore(startDateTime) ||
        endDateTime.isAtSameMomentAs(startDateTime)) {
      endDateTime = endDateTime.add(
        const Duration(days: 1),
      );
    }

    final Duration difference =
    endDateTime.difference(startDateTime);

    final double totalHours =
        difference.inMinutes / 60;

    _workHoursController.text =
        _formatCalculatedHours(totalHours);
  }

  String _formatCalculatedHours(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2);
  }

  Future<void> _pickStartTime() async {
    final TimeOfDay? selectedTime =
    await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );

    if (selectedTime == null || !mounted) {
      return;
    }

    setState(() {
      _startTime = selectedTime;
      _calculateWorkHours();
    });
  }

  Future<void> _pickEndTime() async {
    final TimeOfDay? selectedTime =
    await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );

    if (selectedTime == null || !mounted) {
      return;
    }

    setState(() {
      _endTime = selectedTime;
      _calculateWorkHours();
    });
  }

  void _clearShiftTime() {
    setState(() {
      _startTime = null;
      _endTime = null;
      _workHoursController.clear();
    });
  }

  void _toggleDay(String day) {
    setState(() {
      if (_selectedDayOffs.contains(day)) {
        _selectedDayOffs.remove(day);
      } else {
        _selectedDayOffs.add(day);
      }
    });
  }

  void _submit() {
    final bool isValid =
        _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    if (_selectedColor == null) {
      _showError('Please select a color');
      return;
    }

    if (_selectedDayOffs.isEmpty) {
      _showError(
        'Please select at least one day off',
      );
      return;
    }

    if ((_startTime == null) != (_endTime == null)) {
      _showError(
        'Please select both start time and end time',
      );
      return;
    }

    final ShiftFormState blocState =
        context.read<ShiftFormBloc>().state;

    final double? workHours =
    ShiftFormUtils.parseOptionalDouble(
      _workHoursController.text,
    );

    final double? breakHours =
    ShiftFormUtils.parseOptionalDouble(
      _breakHoursController.text,
    );

    final double? overtimeHours =
    ShiftFormUtils.parseOptionalDouble(
      _overtimeHoursController.text,
    );

    final double? gracePeriod =
    ShiftFormUtils.parseOptionalDouble(
      _gracePeriodController.text,
    );

    final double? bufferTime =
    ShiftFormUtils.parseOptionalDouble(
      _bufferTimeController.text,
    );

    final ShiftModel shift = ShiftModel(
      id: blocState.initialShift?.id ??
          ShiftFormUtils.generateShiftId(),

      shiftName: _shiftNameController.text.trim(),

      color: ShiftFormUtils.colorToHex(
        _selectedColor!,
      ),

      dayOffs: List<String>.from(
        _selectedDayOffs,
      ),

      shiftType: _shiftType,

      isActive: _isActive,

      startTime: ShiftFormUtils.timeToDateTime(
        _startTime,
      ),

      endTime: ShiftFormUtils.timeToDateTime(
        _endTime,
        startTime: _startTime,
      ),

      bufferTimeLimit: double.parse(
        _bufferLimitController.text.trim(),
      ),

      workHours: workHours,

      breakHours: breakHours,

      overtimeHours: overtimeHours,

      gracePeriod: gracePeriod,

      bufferTime: bufferTime,
    );

    context.read<ShiftFormBloc>().add(
      SubmitShiftForm(shift),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShiftFormBloc, ShiftFormState>(
      listener: (context, state) {
        if (state.status == ShiftFormStatus.success) {
          ScaffoldMessenger.of(context)
              .hideCurrentSnackBar();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.successMessage ??
                    'Shift saved successfully',
              ),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pop(context, true);
        }

        if (state.status == ShiftFormStatus.failure) {
          _showError(
            state.errorMessage ??
                'Unable to save shift',
          );
        }
      },
      builder: (context, state) {
        final bool isSubmitting =
            state.status ==
                ShiftFormStatus.submitting;

        return Scaffold(
          backgroundColor: const Color(0xffF5F7FB),

          appBar: AppBar(
            title: Text(
              state.isEditMode
                  ? 'Edit Shift'
                  : 'Create Shift',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
          ),

          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ShiftBasicInformation(
                    shiftNameController:
                    _shiftNameController,
                    selectedShiftType: _shiftType,
                    selectedColor: _selectedColor,
                    isActive: _isActive,
                    availableColors: _colors,
                    onShiftTypeChanged: (value) {
                      setState(() {
                        _shiftType = value;
                      });
                    },
                    onColorChanged: (value) {
                      setState(() {
                        _selectedColor = value;
                      });
                    },
                    onActiveChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  ShiftScheduleSection(
                    days: _days,
                    selectedDayOffs:
                    _selectedDayOffs,
                    startTime: _startTime,
                    endTime: _endTime,
                    onDayChanged: _toggleDay,
                    onSelectStartTime:
                    _pickStartTime,
                    onSelectEndTime: _pickEndTime,
                    onClearTime: _clearShiftTime,
                  ),

                  const SizedBox(height: 16),

                  ShiftHoursSection(
                    bufferLimitController:
                    _bufferLimitController,
                    workHoursController:
                    _workHoursController,
                    breakHoursController:
                    _breakHoursController,
                    overtimeHoursController:
                    _overtimeHoursController,
                    gracePeriodController:
                    _gracePeriodController,
                    bufferTimeController:
                    _bufferTimeController,
                  ),

                  const SizedBox(height: 24),

                  ShiftFormActions(
                    isSubmitting: isSubmitting,
                    onSave: _submit,
                    onCancel: () {
                      Navigator.pop(context, false);
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
  }

  @override
  void dispose() {
    _shiftNameController.dispose();
    _bufferLimitController.dispose();
    _workHoursController.dispose();
    _breakHoursController.dispose();
    _overtimeHoursController.dispose();
    _gracePeriodController.dispose();
    _bufferTimeController.dispose();

    super.dispose();
  }
}