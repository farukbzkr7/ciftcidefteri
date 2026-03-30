import 'package:cifci_rehberi/features/notes/models/note.dart';
import 'package:cifci_rehberi/features/notes/repository/hive_note_repository.dart';
import 'package:cifci_rehberi/features/notes/repository/note_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return HiveNoteRepository(Hive.box<Note>('notes'));
});

