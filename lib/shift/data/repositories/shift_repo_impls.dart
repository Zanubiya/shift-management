

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/models/shift_models.dart';
import '../domain/repositories/shift_repositorys.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  final FirebaseFirestore _firestore;

  ShiftRepositoryImpl({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _shiftsCollection {
    return _firestore.collection('shifts');
  }

  @override
  Future<void> addShift(ShiftModel shift) async {
    try {
      await _shiftsCollection.doc(shift.id).set(
        shift.toMap(),
      );
    } on FirebaseException catch (error) {
      throw Exception(
        'Unable to create shift: ${error.message}',
      );
    } catch (error) {
      throw Exception(
        'Unable to create shift: $error',
      );
    }
  }

  @override
  Future<void> updateShift(ShiftModel shift) async {
    try {
      await _shiftsCollection.doc(shift.id).set(
        shift.toMap(),
        SetOptions(merge: true),
      );
    } on FirebaseException catch (error) {
      throw Exception(
        'Unable to update shift: ${error.message}',
      );
    } catch (error) {
      throw Exception(
        'Unable to update shift: $error',
      );
    }
  }

  @override
  Future<void> deleteShift(String id) async {
    try {
      await _shiftsCollection.doc(id).delete();
    } on FirebaseException catch (error) {
      throw Exception(
        'Unable to delete shift: ${error.message}',
      );
    }
  }

  @override
  Future<ShiftModel?> getShiftById(String id) async {
    final document = await _shiftsCollection.doc(id).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return ShiftModel.fromMap({
      ...document.data()!,
      'id': document.id,
    });
  }

  @override
  Future<List<ShiftModel>> getShifts() async {
    final snapshot = await _shiftsCollection.get();

    return snapshot.docs.map((document) {
      return ShiftModel.fromMap({
        ...document.data(),
        'id': document.id,
      });
    }).toList();
  }

  @override
  Future<List<ShiftModel>> getPaginatedShifts({
    required int page,
    required int pageSize,
    String searchQuery = '',
  }) async {
    final allShifts = await getShifts();

    final query = searchQuery.trim().toLowerCase();

    final filteredShifts = query.isEmpty
        ? allShifts
        : allShifts.where((shift) {
      return shift.shiftName
          .toLowerCase()
          .contains(query) ||
          shift.id.toLowerCase().contains(query);
    }).toList();

    final startIndex = (page - 1) * pageSize;

    if (startIndex >= filteredShifts.length) {
      return [];
    }

    final endIndex =
    (startIndex + pageSize) > filteredShifts.length
        ? filteredShifts.length
        : startIndex + pageSize;

    return filteredShifts.sublist(
      startIndex,
      endIndex,
    );
  }

  @override
  Future<int> getShiftCount({
    String searchQuery = '',
  }) async {
    final shifts = await getShifts();
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return shifts.length;
    }

    return shifts.where((shift) {
      return shift.shiftName
          .toLowerCase()
          .contains(query) ||
          shift.id.toLowerCase().contains(query);
    }).length;
  }
}