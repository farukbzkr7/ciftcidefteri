import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

enum _NoteTone { normal, alacak, borc }

class AddPersonNotesPage extends StatefulWidget {
  final String personId;

  /// Bu format `ALACAK|` / `BORC|` / `NORMAL|` şeklinde gelebilir.
  final String initialToneMarker;

  /// Düzenleme için: örn. `dd.MM.yyyy - ALACAK|metin`
  final String? editNoteLine;

  /// Düzenleme/ön-doldurma için (editNoteLine gelirse bu override olur).
  final String? initialText;

  const AddPersonNotesPage({
    super.key,
    required this.personId,
    this.initialToneMarker = 'NORMAL|',
    this.editNoteLine,
    this.initialText,
  });

  @override
  State<AddPersonNotesPage> createState() => _AddPersonNotesPageState();
}

class _AddPersonNotesPageState extends State<AddPersonNotesPage> {
  final _formKey = GlobalKey<FormState>();

  late _NoteTone _tone;
  final _dateFormat = DateFormat('dd.MM.yyyy', 'tr_TR');
  static const String _brToken = '||BR||';

  final _noteController = TextEditingController();
  final _linkedAmountController = TextEditingController();
  final _focusNode = FocusNode();
  DebtType? _linkedType;
  bool get _isEditing => widget.editNoteLine != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final line = widget.editNoteLine!.trim();
      final dashIdx = line.indexOf(' - ');
      if (dashIdx > 0) {
        final payload = line.substring(dashIdx + 3).trim();
        _tone = _toneFromMarker(payload);
        final strippedText = _stripToneMarker(payload);
        _noteController.text = widget.initialText?.trim().isNotEmpty == true
            ? widget.initialText!.trim()
            : strippedText;
      } else {
        _tone = _toneFromMarker(widget.initialToneMarker);
        if (widget.initialText != null) _noteController.text = widget.initialText!.trim();
      }
    } else {
      _tone = _toneFromMarker(widget.initialToneMarker);
      if (widget.initialText != null) {
        _noteController.text = widget.initialText!.trim();
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _linkedAmountController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  _NoteTone _toneFromMarker(String marker) {
    final trimmed = marker.trim().toUpperCase();
    if (trimmed.startsWith('COLOR1|')) return _NoteTone.alacak;
    if (trimmed.startsWith('COLOR2|')) return _NoteTone.borc;
    if (trimmed.startsWith('COLOR3|')) return _NoteTone.normal;
    if (trimmed.startsWith('ALACAK|')) return _NoteTone.alacak;
    if (trimmed.startsWith('BORC|')) return _NoteTone.borc;
    return _NoteTone.normal;
  }

  String _toneMarker(_NoteTone tone) {
    switch (tone) {
      case _NoteTone.alacak:
        return 'COLOR1|';
      case _NoteTone.borc:
        return 'COLOR2|';
      case _NoteTone.normal:
        return 'COLOR3|';
    }
  }

  String _stripToneMarker(String payload) {
    final trimmed = payload.trim();
    if (trimmed.startsWith('COLOR1|')) {
      return trimmed.substring('COLOR1|'.length).trim();
    }
    if (trimmed.startsWith('COLOR2|')) {
      return trimmed.substring('COLOR2|'.length).trim();
    }
    if (trimmed.startsWith('COLOR3|')) {
      return trimmed.substring('COLOR3|'.length).trim();
    }
    if (trimmed.startsWith('ALACAK|')) {
      return trimmed.substring('ALACAK|'.length).trim();
    }
    if (trimmed.startsWith('BORC|')) {
      return trimmed.substring('BORC|'.length).trim();
    }
    if (trimmed.startsWith('NORMAL|')) {
      return trimmed.substring('NORMAL|'.length).trim();
    }
    return trimmed;
  }

  Color _toneColor(_NoteTone tone) {
    switch (tone) {
      case _NoteTone.alacak:
        return Colors.red;
      case _NoteTone.borc:
        return Colors.green;
      case _NoteTone.normal:
        return Colors.orange[700] ?? Colors.orange;
    }
  }

  Widget _buildColorDot({
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: selected ? 28.w : 24.w,
        height: selected ? 28.w : 24.w,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.black87 : Colors.white,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }

  Future<Person?> _loadPerson() async {
    final personsBox = HiveService.getBox<Person>('persons');
    return personsBox.get(widget.personId);
  }

  Future<String?> _appendNote(String text) async {
    final raw = text.trim();
    if (raw.isEmpty) return null;

    final person = await _loadPerson();
    if (person == null) return null;

    final nowStr = _dateFormat.format(DateTime.now());
    final marker = _toneMarker(_tone);
    // Person.note satır satır parse ediliyor (`\n` ile).
    // Çok satırlı notu tek kart olarak göstermek için yeni satırları token'a çeviriyoruz.
    final normalizedPayload = raw
        .replaceAll('\r\n', _brToken)
        .replaceAll('\n', _brToken)
        .replaceAll('\r', _brToken)
        .trim();

    final newLine = '$nowStr - $marker$normalizedPayload';

    final existing = person.note?.trim();
    final next = (existing == null || existing.isEmpty)
        ? newLine
        : '$existing\n$newLine';

    final updated = Person(
      id: person.id,
      name: person.name,
      phone: person.phone,
      note: next,
    );
    HiveService.getBox<Person>('persons').put(updated.id, updated);
    return newLine;
  }

  double _parseAmount(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(digitsOnly) ?? 0;
  }

  Future<void> _createLinkedTransaction({
    required String sourceNoteLine,
    required String notePlainText,
  }) async {
    if (_linkedType == null) return;
    final amount = _parseAmount(_linkedAmountController.text);
    if (amount <= 0) return;

    final ref = base64Url.encode(utf8.encode(sourceNoteLine.trim()));
    final tx = DebtTransaction(
      id: const Uuid().v4(),
      personId: widget.personId,
      type: _linkedType!,
      amount: amount,
      note: '[[NREF:$ref]]$notePlainText',
      date: DateTime.now(),
    );

    HiveService.getBox<DebtTransaction>('debt_transactions').put(tx.id, tx);
  }

  Future<void> _editNoteLine(String updatedPayloadText) async {
    if (widget.editNoteLine == null) return;
    final rawLine = widget.editNoteLine!.trim();

    final person = await _loadPerson();
    if (person == null) return;

    final dashIdx = rawLine.indexOf(' - ');
    if (dashIdx <= 0) return;

    final datePart = rawLine.substring(0, dashIdx).trim();
    final updatedText = updatedPayloadText
        .trim()
        .replaceAll('\r\n', _brToken)
        .replaceAll('\n', _brToken)
        .replaceAll('\r', _brToken)
        .trim();

    if (updatedText.isEmpty) return;

    final marker = _toneMarker(_tone);
    final updatedLine = '$datePart - $marker$updatedText';

    final existingNote = person.note?.trim();
    if (existingNote == null || existingNote.isEmpty) return;

    final lines = existingNote
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final idx = lines.indexWhere((l) => l == rawLine);
    if (idx < 0) return;

    lines[idx] = updatedLine;

    final updated = Person(
      id: person.id,
      name: person.name,
      phone: person.phone,
      note: lines.join('\n').trim(),
    );
    HiveService.getBox<Person>('persons').put(updated.id, updated);
  }

  Future<void> _saveAndClose() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;

    if (!_isEditing && _linkedType != null) {
      final amount = _parseAmount(_linkedAmountController.text);
      if (amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İşlem için geçerli bir tutar giriniz')),
        );
        return;
      }
    }

    if (_isEditing) {
      await _editNoteLine(text);
    } else {
      final sourceLine = await _appendNote(text);
      if (sourceLine != null) {
        await _createLinkedTransaction(
          sourceNoteLine: sourceLine,
          notePlainText: text.replaceAll('\n', ' ').trim(),
        );
      }
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final toneColor = _toneColor(_tone);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Not ekle'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          TextButton(
            onPressed: _saveAndClose,
            child: Text(
              'Kaydet',
              style: TextStyle(
                color: toneColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'Renk:',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    _buildColorDot(
                      color: Colors.red,
                      selected: _tone == _NoteTone.alacak,
                      onTap: () => setState(() => _tone = _NoteTone.alacak),
                    ),
                    SizedBox(width: 8.w),
                    _buildColorDot(
                      color: Colors.green,
                      selected: _tone == _NoteTone.borc,
                      onTap: () => setState(() => _tone = _NoteTone.borc),
                    ),
                    SizedBox(width: 8.w),
                    _buildColorDot(
                      color: Colors.orange,
                      selected: _tone == _NoteTone.normal,
                      onTap: () => setState(() => _tone = _NoteTone.normal),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 520.w),
                    child: TextFormField(
                      controller: _noteController,
                      focusNode: _focusNode,
                      maxLines: 8,
                      minLines: 6,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        labelText: 'Not',
                        hintText: 'Örn: Ali’ye 5 ton balya yaptım...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        prefixIcon: Icon(
                          Icons.note,
                          color: toneColor,
                          size: 18.sp,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Not metni zorunludur';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                if (!_isEditing) ...[
                  Text(
                    'İstersen bu nota işlem de ekle',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Sadece Not'),
                          selected: _linkedType == null,
                          onSelected: (_) => setState(() => _linkedType = null),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Alacak Ekle'),
                          selected: _linkedType == DebtType.alacak,
                          selectedColor: Colors.green,
                          onSelected: (_) => setState(() => _linkedType = DebtType.alacak),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Borç Ekle'),
                          selected: _linkedType == DebtType.borc,
                          selectedColor: Colors.red,
                          onSelected: (_) => setState(() => _linkedType = DebtType.borc),
                        ),
                      ),
                    ],
                  ),
                  if (_linkedType != null) ...[
                    SizedBox(height: 10.h),
                    TextFormField(
                      controller: _linkedAmountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'İşlem Tutarı',
                        hintText: 'Örn: 3500',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        prefixIcon: const Icon(Icons.attach_money),
                      ),
                    ),
                  ],
                  SizedBox(height: 20.h),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      await _saveAndClose();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: toneColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Kaydet',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

