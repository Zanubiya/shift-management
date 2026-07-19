class ShiftModel {
  final String id;
  final String shiftName;
  final String color;
  final List<String> dayOffs;
  final String shiftType;
  final bool isActive;

  final DateTime? startTime;
  final DateTime? endTime;

  final double? workHours;
  final double? breakHours;
  final double? overtimeHours;
  final double? gracePeriod;
  final double? bufferTime;

  final double bufferTimeLimit;

  const ShiftModel({
    required this.id,
    required this.shiftName,
    required this.color,
    required this.dayOffs,
    required this.shiftType,
    required this.bufferTimeLimit,
    this.isActive = true,
    this.startTime,
    this.endTime,
    this.workHours,
    this.breakHours,
    this.overtimeHours,
    this.gracePeriod,
    this.bufferTime,
  });

  /// Creates a modified copy of the shift.
  /// This is useful while editing an existing shift.
  ShiftModel copyWith({
    String? id,
    String? shiftName,
    String? color,
    List<String>? dayOffs,
    String? shiftType,
    bool? isActive,
    DateTime? startTime,
    DateTime? endTime,
    double? workHours,
    double? breakHours,
    double? overtimeHours,
    double? gracePeriod,
    double? bufferTime,
    double? bufferTimeLimit,
  }) {
    return ShiftModel(
      id: id ?? this.id,
      shiftName: shiftName ?? this.shiftName,
      color: color ?? this.color,
      dayOffs: dayOffs ?? this.dayOffs,
      shiftType: shiftType ?? this.shiftType,
      isActive: isActive ?? this.isActive,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      workHours: workHours ?? this.workHours,
      breakHours: breakHours ?? this.breakHours,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      gracePeriod: gracePeriod ?? this.gracePeriod,
      bufferTime: bufferTime ?? this.bufferTime,
      bufferTimeLimit: bufferTimeLimit ?? this.bufferTimeLimit,
    );
  }

  /// Converts the object into a map.
  /// Useful for Firebase, API requests, or local storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shiftName': shiftName,
      'color': color,
      'dayOffs': dayOffs,
      'shiftType': shiftType,
      'isActive': isActive,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'workHours': workHours,
      'breakHours': breakHours,
      'overtimeHours': overtimeHours,
      'gracePeriod': gracePeriod,
      'bufferTime': bufferTime,
      'bufferTimeLimit': bufferTimeLimit,
    };
  }

  /// Creates a ShiftModel from Firebase/API data.
  factory ShiftModel.fromMap(Map<String, dynamic> map) {
    return ShiftModel(
      id: map['id']?.toString() ?? '',
      shiftName: map['shiftName']?.toString() ?? '',
      color: map['color']?.toString() ?? '',
      dayOffs: List<String>.from(map['dayOffs'] ?? []),
      shiftType: map['shiftType']?.toString() ?? 'Fixed',
      isActive: map['isActive'] as bool? ?? true,
      startTime: _parseDateTime(map['startTime']),
      endTime: _parseDateTime(map['endTime']),
      workHours: _parseDouble(map['workHours']),
      breakHours: _parseDouble(map['breakHours']),
      overtimeHours: _parseDouble(map['overtimeHours']),
      gracePeriod: _parseDouble(map['gracePeriod']),
      bufferTime: _parseDouble(map['bufferTime']),
      bufferTimeLimit: _parseDouble(map['bufferTimeLimit']) ?? 0,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value.toString());
  }

  static double? _parseDouble(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }
}