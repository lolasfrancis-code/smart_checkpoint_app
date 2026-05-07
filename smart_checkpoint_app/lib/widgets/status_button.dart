import 'package:flutter/material.dart';
import '../models/checkpoint.dart';

/// A styled button for selecting a checkpoint status (Open / Closed / Crowded)
class StatusButton extends StatelessWidget {
  final CheckpointStatus status;
  final CheckpointStatus current;
  final VoidCallback onTap;

  const StatusButton({
    super.key,
    required this.status,
    required this.current,
    required this.onTap,
  });

  Color get _color {
    switch (status) {
      case CheckpointStatus.open:
        return Colors.green;
      case CheckpointStatus.closed:
        return Colors.red;
      case CheckpointStatus.crowded:
        return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSelected = status == current;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? _color : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? _color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _color.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : [],
        ),
        child: Text(
          '${status.emoji}  ${status.label}',
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
