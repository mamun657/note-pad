import 'package:flutter/material.dart';
import 'package:test_app/screen/node_card.dart';
import 'package:test_app/database/notes_database.dart';
import 'package:test_app/screen/note_dialog.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];

  static const List<Color> _palette = [
    Colors.white,
    Color(0xFFFFCDD2),
    Color(0xFFC8E6C9),
    Color(0xFFBBDEFB),
    Color(0xFFFFF9C4),
    Color(0xFFD1C4E9),
  ];

  @override
  void initState() {
    super.initState();
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    final fetchedNotes = await NotesDatabase.instance.getNotes();
    setState(() => notes = fetchedNotes);
  }

  Future<void> _addNoteFromDialog() async {
    await showDialog(
      context: context,
      builder: (_) => NoteDialog(
        onSave: (title, description, colorIndex) async {
          await NotesDatabase.instance.addNote(
            title,
            description,
            DateTime.now().toIso8601String(),
            colorIndex,
          );
        },
      ),
    );
    await fetchNotes();
  }

  Future<void> _editNote(Map<String, dynamic> note) async {
    await showDialog(
      context: context,
      builder: (_) => NoteDialog(
        note: note,
        onSave: (title, description, colorIndex) async {
          await NotesDatabase.instance.updateNote(
            note['id'],
            title,
            description,
            DateTime.now().toIso8601String(),
            colorIndex,
          );
        },
      ),
    );
    await fetchNotes();
  }

  Future<void> _deleteNote(Map<String, dynamic> note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await NotesDatabase.instance.deleteNote(note['id']);
      await fetchNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes")),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNoteFromDialog,
        child: const Icon(Icons.add),
      ),
      body: notes.isEmpty
          ? const Center(child: Text("No notes yet"))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                final note = notes[index];
                final colorIndex = note['color'] ?? 0;
            return NoteCard(
              title: note['title'] ?? '',
              description: note['description'] ?? '',
              date: note['date'] ?? '',
              backgroundColor: _palette[colorIndex % _palette.length],
              onEdit: () => _editNote(note),
              onDelete: () => _deleteNote(note),
            );
              },
            ),
    );
  }
}
