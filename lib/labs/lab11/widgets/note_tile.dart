import 'package:flutter/material.dart';

import '../models/note_item.dart';
import '../../../theme/app_theme.dart';

class NoteTile extends StatelessWidget {
  const NoteTile({
    super.key,
    required this.note,
    required this.onToggle,
    required this.onDelete,
  });

  final NoteItem note;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${note.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: const Card(
        color: AppColors.red,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.delete, color: Colors.white),
          ),
        ),
      ),
      child: Card(
        child: ListTile(
          onTap: onToggle,
          leading: Checkbox(
            key: ValueKey('check_${note.id}'),
            value: note.isCompleted,
            onChanged: (_) => onToggle(),
          ),
          title: Text(
            note.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: note.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(note.dateText),
          trailing: IconButton(
            key: ValueKey('delete_${note.id}'),
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}
