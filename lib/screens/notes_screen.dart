import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note_item.dart';
import '../theme/season_palette.dart';
import '../widgets/responsive_center.dart';

/// Lab 11: Local Storage. Everything on this screen is saved with
/// SharedPreferences, so it is still here after a full restart of the app:
///   * the display name   (key: user_display_name)
///   * the list of notes  (key: saved_notes, a JSON string)
/// Dark mode (key: app_theme_dark_mode) is saved in main.dart.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.prefs});

  final SharedPreferences prefs;

  static const String nameKey = 'user_display_name';
  static const String notesKey = 'saved_notes';

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String _userName = 'Guest User';
  List<NoteItem> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Reads the saved name and notes (called once, when the screen opens).
  void _loadData() {
    _userName = widget.prefs.getString(NotesScreen.nameKey) ?? 'Guest User';
    _nameController.text = _userName == 'Guest User' ? '' : _userName;
    _notes = NoteItem.decodeList(widget.prefs.getString(NotesScreen.notesKey));
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (name.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please enter a display name')),
      );
      return;
    }
    await widget.prefs.setString(NotesScreen.nameKey, name);
    if (!mounted) return;
    setState(() => _userName = name);
    messenger.showSnackBar(const SnackBar(content: Text('Name saved')));
  }

  /// Converts the whole list to JSON text and stores it.
  Future<void> _saveNotes() async {
    await widget.prefs.setString(NotesScreen.notesKey, NoteItem.encodeList(_notes));
  }

  Future<void> _addNote() async {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final note = NoteItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      dateText: '${now.day}.${now.month}.${now.year}',
    );

    setState(() => _notes.insert(0, note)); // newest note on top
    _noteController.clear();
    await _saveNotes();
  }

  Future<void> _toggleNote(NoteItem note, bool? value) async {
    setState(() => note.isCompleted = value ?? false);
    await _saveNotes();
  }

  Future<void> _deleteNote(NoteItem note) async {
    setState(() => _notes.remove(note));
    await _saveNotes();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Notes')),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Hello, $_userName', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _saveName, child: const Text('Save')),
              ],
            ),
            const SizedBox(height: 24),
            Text('Notes', style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'New note',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _addNote, child: const Text('Add')),
              ],
            ),
            const SizedBox(height: 12),
            if (_notes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text('No notes yet',
                      style: TextStyle(color: p.coffee)),
                ),
              ),
            for (final note in _notes)
              Card(
                color: p.creamLight,
                child: ListTile(
                  leading: Checkbox(
                    value: note.isCompleted,
                    onChanged: (value) => _toggleNote(note, value),
                  ),
                  title: Text(
                    note.title,
                    style: TextStyle(
                      decoration: note.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(note.dateText),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteNote(note),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
