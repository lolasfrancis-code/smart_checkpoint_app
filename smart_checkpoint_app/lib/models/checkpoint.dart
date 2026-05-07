import 'package:cloud_firestore/cloud_firestore.dart';

/// Possible status values for each checkpoint direction
enum CheckpointStatus { open, closed, crowded }

/// Extension to get display label and emoji for each status
extension StatusExtension on CheckpointStatus {
  String get label {
    switch (this) {
      case CheckpointStatus.open:
        return 'Open';
      case CheckpointStatus.closed:
        return 'Closed';
      case CheckpointStatus.crowded:
        return 'Crowded';
    }
  }

  String get emoji {
    switch (this) {
      case CheckpointStatus.open:
        return '🟢';
      case CheckpointStatus.closed:
        return '🔴';
      case CheckpointStatus.crowded:
        return '🟡';
    }
  }
}

/// Convert a Firestore string back to CheckpointStatus enum
CheckpointStatus statusFromString(String s) {
  switch (s) {
    case 'closed':
      return CheckpointStatus.closed;
    case 'crowded':
      return CheckpointStatus.crowded;
    default:
      return CheckpointStatus.open;
  }
}

/// Data model representing a single checkpoint on the map
class Checkpoint {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final CheckpointStatus entranceStatus;
  final CheckpointStatus exitStatus;

  Checkpoint({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.entranceStatus,
    required this.exitStatus,
  });

  /// Create a Checkpoint from a Firestore document snapshot
  factory Checkpoint.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Checkpoint(
      id: doc.id,
      name: d['name'] ?? 'Unnamed',
      lat: (d['lat'] ?? 0.0).toDouble(),
      lng: (d['lng'] ?? 0.0).toDouble(),
      entranceStatus: statusFromString(d['entranceStatus'] ?? 'open'),
      exitStatus: statusFromString(d['exitStatus'] ?? 'open'),
    );
  }

  /// Convert Checkpoint to a map for Firestore storage
  Map<String, dynamic> toMap() => {
        'name': name,
        'lat': lat,
        'lng': lng,
        'entranceStatus': entranceStatus.name,
        'exitStatus': exitStatus.name,
      };
}
