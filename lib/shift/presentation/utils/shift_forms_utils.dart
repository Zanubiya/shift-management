import 'package:flutter/material.dart';

class ShiftFormUtils {
  static String? validateRequiredNumber(
      String? value,
      String fieldName,
      ) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    final number = double.tryParse(value.trim());

    if (number == null) {
      return 'Enter a valid number';
    }

    if (number <= 0) {
      return '$fieldName must be greater than zero';
    }

    return null;
  }

  static String? validateOptionalNumber(
      String? value,
      String fieldName,
      ) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final number = double.tryParse(value.trim());

    if (number == null) {
      return 'Enter a valid number';
    }

    if (number <= 0) {
      return '$fieldName must be greater than zero';
    }

    return null;
  }

  static double? parseOptionalDouble(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    return double.tryParse(value.trim());
  }

  static String colorToHex(Color color) {
    final colorValue = color.toARGB32() & 0xFFFFFF;

    return '#${colorValue.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static Color colorFromHex(String value) {
    final cleanValue = value.replaceAll('#', '').trim();

    if (cleanValue.length != 6) {
      return const Color(0xff2563EB);
    }

    return Color(
      int.parse('FF$cleanValue', radix: 16),
    );
  }

  static DateTime? timeToDateTime(
      TimeOfDay? time, {
        TimeOfDay? startTime,
      }) {
    if (time == null) {
      return null;
    }

    final now = DateTime.now();

    var result = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (startTime != null) {
      final selectedMinutes =
          time.hour * 60 + time.minute;

      final startMinutes =
          startTime.hour * 60 + startTime.minute;

      if (selectedMinutes <= startMinutes) {
        result = result.add(
          const Duration(days: 1),
        );
      }
    }

    return result;
  }

  static String formatNumber(double? value) {
    if (value == null) {
      return '';
    }

    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  static String generateShiftId() {
    final timestamp =
    DateTime.now().millisecondsSinceEpoch.toString();

    return 'SH${timestamp.substring(timestamp.length - 6)}';
  }
}