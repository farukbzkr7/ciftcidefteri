import 'package:cifci_rehberi/features/notes/models/note.dart';
import 'package:cifci_rehberi/features/notes/repository/note_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NoteViewModel extends StateNotifier<List<Note>> {
  final NoteRepository _repository;

  NoteViewModel(this._repository) : super([]);

  Future<void> loadNotes() async {
    try {
      final notes = await _repository.getNotes();
      if (mounted) {
        state = notes;
      }
    } catch (e) {
      print('Error loading notes: $e');
    }
  }

  Future<void> addNote(Note note) async {
    try {
      await _repository.addNote(note);
      state = [note, ...state];
    } catch (e) {
      print('Error adding note: $e');
    }
  }

  Future<void> updateNote(Note note) async {
    try {
      await _repository.updateNote(note);
      state = state
          .map((n) => n.id == note.id ? note : n)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      print('Error updating note: $e');
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _repository.deleteNote(id);
      state = state.where((n) => n.id != id).toList();
    } catch (e) {
      print('Error deleting note: $e');
    }
  }
}

