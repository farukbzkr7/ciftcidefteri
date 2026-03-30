import 'package:cifci_rehberi/features/notes/modelview/note_view_model.dart';
import 'package:cifci_rehberi/features/notes/models/note.dart';
import 'package:cifci_rehberi/features/notes/provider/note_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final noteViewModelProvider =
    StateNotifierProvider<NoteViewModel, List<Note>>((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  final viewModel = NoteViewModel(repository);
  viewModel.loadNotes();
  return viewModel;
});

