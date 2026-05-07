import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/checkpoint.dart';

/// Handles all Firestore CRUD operations for checkpoints
class CheckpointService {
  final CollectionReference _col =
      FirebaseFirestore.instance.collection('checkpoints');

  /// Real-time stream of all checkpoints from Firestore
  Stream<List<Checkpoint>> checkpointsStream() {
    return _col.orderBy('name').snapshots().map(
          (snap) => snap.docs.map((d) => Checkpoint.fromDoc(d)).toList(),
        );
  }

  /// Add a new checkpoint document to Firestore
  Future<void> addCheckpoint(Checkpoint cp) async {
    await _col.add(cp.toMap());
  }

  /// Update entrance and/or exit status for a checkpoint
  Future<void> updateStatus(
    String id, {
    CheckpointStatus? entranceStatus,
    CheckpointStatus? exitStatus,
  }) async {
    final Map<String, dynamic> update = {};
    if (entranceStatus != null) {
      update['entranceStatus'] = entranceStatus.name;
    }
    if (exitStatus != null) {
      update['exitStatus'] = exitStatus.name;
    }
    if (update.isNotEmpty) {
      await _col.doc(id).update(update);
    }
  }

  /// Delete a checkpoint document from Firestore
  Future<void> deleteCheckpoint(String id) async {
    await _col.doc(id).delete();
  }
}
