import 'package:cifci_rehberi/features/notes/models/note.dart';
import 'package:cifci_rehberi/features/notes/repository/note_repository.dart';
import 'package:hive/hive.dart';

class HiveNoteRepository implements NoteRepository {
  final Box<Note> _box;

  HiveNoteRepository(this._box);

  @override
  Future<List<Note>> getNotes() async {
    if (!_box.isOpen) {
      throw Exception('Hive box is not open.');
    }
    return _box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Note?> getNote(String id) async {
    if (!_box.isOpen) {
      throw Exception('Hive box is not open.');
    }
    return _box.get(id);
  }

  @override
  Future<void> addNote(Note note) async {
    if (!_box.isOpen) {
      throw Exception('Hive box is not open.');
    }
    await _box.put(note.id, note);
    print('Note successfully added: ${note.id}');
  }

  @override
  Future<void> updateNote(Note note) async {
    if (!_box.isOpen) {
      throw Exception('Hive box is not open.');
    }
    await _box.put(note.id, note);
    print('Note successfully updated: ${note.id}');
  }

  @override
  Future<void> deleteNote(String id) async {
    if (id.isEmpty) {
      throw Exception('Note ID cannot be null or empty.');
    }
    if (!_box.isOpen) {
      throw Exception('Hive box is not open.');
    }
    await _box.delete(id);
    print('Note successfully deleted: $id');
  }
}

