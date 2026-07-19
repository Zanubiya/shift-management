import '../models/shift_models.dart';

abstract class ShiftRepository {
  Future<List<ShiftModel>> getShifts();

  Future<List<ShiftModel>> getPaginatedShifts({
    required int page,
    required int pageSize,
    String searchQuery = '',
  });

  Future<int> getShiftCount({
    String searchQuery = '',
  });

  Future<ShiftModel?> getShiftById(String id);

  Future<void> addShift(ShiftModel shift);

  Future<void> updateShift(ShiftModel shift);

  Future<void> deleteShift(String id);
}