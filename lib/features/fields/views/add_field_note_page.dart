import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/fields/models/field_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

class AddFieldNotePage extends StatefulWidget {
  final String fieldId;
  final String? noteId;

  const AddFieldNotePage({
    super.key,
    required this.fieldId,
    this.noteId,
  });

  @override
  State<AddFieldNotePage> createState() => _AddFieldNotePageState();
}

class _AddFieldNotePageState extends State<AddFieldNotePage> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.noteId != null;
    if (_isEditing) {
      _loadNote();
    }
  }

  void _loadNote() {
    final notesBox = HiveService.getBox<FieldNote>('field_notes');
    final note = notesBox.get(widget.noteId!);
    if (note != null) {
      _noteController.text = note.note;
      _selectedDate = note.date;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final notesBox = HiveService.getBox<FieldNote>('field_notes');

      if (_isEditing) {
        // Düzenleme
        final existingNote = notesBox.get(widget.noteId!);
        if (existingNote != null) {
          final updatedNote = FieldNote(
            id: existingNote.id,
            fieldId: existingNote.fieldId,
            date: _selectedDate,
            note: _noteController.text.trim(),
          );
          notesBox.put(updatedNote.id, updatedNote);
        }
      } else {
        // Yeni not
        final note = FieldNote(
          id: const Uuid().v4(),
          fieldId: widget.fieldId,
          date: _selectedDate,
          note: _noteController.text.trim(),
        );
        notesBox.put(note.id, note);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Not güncellendi' : 'Not eklendi'),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEditing ? 'Notu Düzenle' : 'Yeni Not Ekle',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tarih Seçimi
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Tarih: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24.h),

              // Not Metni
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Not',
                  hintText: 'Örn: 2024.02.02 tarihinde ekildi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.note),
                ),
                maxLines: 8,
                style: TextStyle(fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Not metni zorunludur';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32.h),

              // Kaydet Butonu
              ElevatedButton(
                onPressed: _saveNote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Güncelle' : 'Kaydet',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



