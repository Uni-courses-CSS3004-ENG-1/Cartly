import 'package:flutter/material.dart';

import '../models/note_item.dart';
import '../../../services/storage_service.dart';
import '../../../theme/app_theme.dart';
import '../widgets/note_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.storage,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final StorageService storage;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _userName = widget.storage.loadUserName();
  late final _nameController = TextEditingController(
    text: _userName == StorageService.defaultUserName ? '' : _userName,
  );

  late final List<NoteItem> _notes = widget.storage.loadNotes();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showMessage(String text, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _saveNotes() => widget.storage.saveNotes(_notes);

  Future<void> _addNote() async {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final note = NoteItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      dateText: formatDate(now),
    );

    setState(() => _notes.insert(0, note));
    _noteController.clear();
    await _saveNotes();
  }

  Future<void> _toggleNote(NoteItem note) async {
    final index = _notes.indexOf(note);
    if (index == -1) return;
    setState(
      () => _notes[index] = note.copyWith(isCompleted: !note.isCompleted),
    );
    await _saveNotes();
  }

  Future<void> _deleteNote(NoteItem note) async {
    final index = _notes.indexOf(note);
    if (index == -1) return;
    setState(() => _notes.removeAt(index));
    _showMessage(
      'Deleted "${note.title}"',
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () async {
          setState(() => _notes.insert(index, note));
          await _saveNotes();
        },
      ),
    );
    await _saveNotes();
  }

  Future<void> _saveUserName() async {
    final name = _nameController.text.trim();
    FocusScope.of(context).unfocus();

    if (name.isEmpty) {
      _showMessage('Please enter a username first');
      return;
    }

    setState(() => _userName = name);
    _showMessage('Saved "$name"');
    await widget.storage.saveUserName(name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text.rich(
          TextSpan(
            style: TextStyle(fontWeight: FontWeight.w800),
            children: [
              TextSpan(text: 'notes'),
              TextSpan(
                text: '.vault',
                style: TextStyle(color: AppColors.orange),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        children: [
          _Header(userName: _userName),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle('Settings'),
                Card(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const Key('userNameField'),
                                controller: _nameController,
                                onSubmitted: (_) => _saveUserName(),
                                decoration: const InputDecoration(
                                  labelText: 'Username',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              key: const Key('saveUserNameButton'),
                              onPressed: _saveUserName,
                              child: const Text('Save'),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const Key('darkModeSwitch'),
                        secondary: const Icon(
                          Icons.dark_mode_outlined,
                          color: AppColors.orange,
                        ),
                        title: const Text('Dark Mode'),
                        value: widget.isDarkMode,
                        onChanged: widget.onDarkModeChanged,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle('My Notes (${_notes.length})'),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('noteField'),
                        controller: _noteController,
                        onSubmitted: (_) => _addNote(),
                        decoration: const InputDecoration(
                          hintText: 'Write a new note…',
                          prefixIcon: Icon(Icons.edit_note),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      key: const Key('addNoteButton'),
                      onPressed: _addNote,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        foregroundColor: Colors.black,
                        fixedSize: const Size(54, 54),
                      ),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_notes.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 48,
                              color: AppColors.orange,
                            ),
                            SizedBox(height: 12),
                            Text('No notes yet. Add your first one!'),
                          ],
                        ),
                      ),
                    ),
                  ),
                for (final note in _notes)
                  NoteTile(
                    key: ValueKey(note.id),
                    note: note,
                    onToggle: () => _toggleNote(note),
                    onDelete: () => _deleteNote(note),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navyLight, AppColors.navySoft],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.black,
            child: Text(
              userName.characters.first.toUpperCase(),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  userName,
                  key: const Key('headerUserName'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String formatDate(DateTime d) {
  const months = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';
  final month = months.split(' ')[d.month - 1];
  final hour = d.hour.toString().padLeft(2, '0');
  final minute = d.minute.toString().padLeft(2, '0');
  return '${d.day} $month ${d.year}, $hour:$minute';
}
