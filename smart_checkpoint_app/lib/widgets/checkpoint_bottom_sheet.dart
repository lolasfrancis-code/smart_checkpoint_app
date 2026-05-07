import 'package:flutter/material.dart';
import '../models/checkpoint.dart';
import '../services/checkpoint_service.dart';
import 'status_button.dart';

/// Bottom sheet displayed when a map marker is tapped.
/// Shows checkpoint details and allows status updates.
class CheckpointBottomSheet extends StatefulWidget {
  final Checkpoint checkpoint;
  final bool isAdmin;
  final CheckpointService service;

  const CheckpointBottomSheet({
    super.key,
    required this.checkpoint,
    required this.isAdmin,
    required this.service,
  });

  @override
  State<CheckpointBottomSheet> createState() => _CheckpointBottomSheetState();
}

class _CheckpointBottomSheetState extends State<CheckpointBottomSheet> {
  late CheckpointStatus _entrance;
  late CheckpointStatus _exit;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _entrance = widget.checkpoint.entranceStatus;
    _exit = widget.checkpoint.exitStatus;
  }

  Future<void> _saveChanges() async {
    setState(() => _saving = true);
    await widget.service.updateStatus(
      widget.checkpoint.id,
      entranceStatus: _entrance,
      exitStatus: _exit,
    );
    setState(() => _saving = false);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteCheckpoint() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Checkpoint'),
        content: Text(
            'Are you sure you want to delete "${widget.checkpoint.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await widget.service.deleteCheckpoint(widget.checkpoint.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.location_on, color: Color(0xFF1A237E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.checkpoint.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (widget.isAdmin)
                  IconButton(
                    onPressed: _deleteCheckpoint,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete Checkpoint',
                  ),
              ],
            ),
            const Divider(height: 24),

            // ── Entrance Status ───────────────────────────────────────────
            const Text(
              'Entrance Status',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: CheckpointStatus.values.map((s) {
                return StatusButton(
                  status: s,
                  current: _entrance,
                  onTap: () => setState(() => _entrance = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // ── Exit Status ───────────────────────────────────────────────
            const Text(
              'Exit Status',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: CheckpointStatus.values.map((s) {
                return StatusButton(
                  status: s,
                  current: _exit,
                  onTap: () => setState(() => _exit = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Save Button ───────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
