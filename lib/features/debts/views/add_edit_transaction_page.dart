import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class AddEditTransactionPage extends StatefulWidget {
  final String? personId; // Eğer person detail'den geliyorsa
  final DebtTransaction? transaction;
  final String? initialNote;
  final DebtType? initialType;
  final String? initialSourceNoteLine;

  const AddEditTransactionPage({
    super.key,
    this.personId,
    this.transaction,
    this.initialNote,
    this.initialType,
    this.initialSourceNoteLine,
  });

  @override
  State<AddEditTransactionPage> createState() => _AddEditTransactionPageState();
}

class _AddEditTransactionPageState extends State<AddEditTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  DebtType _selectedType = DebtType.alacak;
  DateTime _selectedDate = DateTime.now();
  String? _selectedPersonId;

  String? _extractNoteRefMarker(String? note) {
    if (note == null) return null;
    final match = RegExp(r'^\[\[NREF:([A-Za-z0-9_\-=\+\/]+)\]\]').firstMatch(note);
    return match?.group(1);
  }

  String _stripNoteRefMarker(String note) {
    return note.replaceFirst(RegExp(r'^\[\[NREF:[A-Za-z0-9_\-=\+\/]+\]\]'), '');
  }

  String _formatAmount(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) return '';
    final number = int.tryParse(digitsOnly) ?? 0;
    final formatted = NumberFormat('#,##0', 'en_US').format(number);
    return formatted;
  }

  double _parseAmount(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(digitsOnly) ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    _selectedPersonId = widget.personId;
    
    if (widget.transaction != null) {
      _selectedType = widget.transaction!.type;
      _selectedDate = widget.transaction!.date;
      _amountController.text = _formatAmount(widget.transaction!.amount.toStringAsFixed(0));
      final note = widget.transaction!.note ?? '';
      _noteController.text = _stripNoteRefMarker(note);
      _selectedPersonId = widget.transaction!.personId;
    } else {
      if (widget.initialType != null) {
        _selectedType = widget.initialType!;
      }
      if (widget.initialNote != null && widget.initialNote!.trim().isNotEmpty) {
        _noteController.text = widget.initialNote!.trim();
      }
    }
    
    _amountController.addListener(() {
      final text = _amountController.text;
      final formatted = _formatAmount(text);
      if (text != formatted) {
        final base = _amountController.selection.baseOffset;
        final safeOffset = formatted.isEmpty
            ? 0
            : (base < 0
                ? formatted.length
                : (base > formatted.length ? formatted.length : base));
        _amountController.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: safeOffset),
        );
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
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

  void _saveTransaction() {
    if (_formKey.currentState!.validate()) {
      if (_selectedPersonId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen bir kişi seçiniz')),
        );
        return;
      }

      final amount = _parseAmount(_amountController.text);
      if (amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Geçerli bir tutar giriniz')),
        );
        return;
      }

      final transaction = DebtTransaction(
        id: widget.transaction?.id ?? const Uuid().v4(),
        personId: _selectedPersonId!,
        type: _selectedType,
        date: _selectedDate,
        amount: amount,
        note: () {
          final plain = _noteController.text.trim();
          final existingRef = _extractNoteRefMarker(widget.transaction?.note);
          final newRef = widget.initialSourceNoteLine == null
              ? null
              : base64Url.encode(utf8.encode(widget.initialSourceNoteLine!));
          final ref = existingRef ?? newRef;
          if (plain.isEmpty) return null;
          if (ref == null) return plain;
          return '[[NREF:$ref]]$plain';
        }(),
      );

      final transactionsBox = HiveService.getBox<DebtTransaction>('debt_transactions');
      transactionsBox.put(transaction.id, transaction);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.transaction == null
              ? 'İşlem başarıyla eklendi'
              : 'İşlem güncellendi'),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final personsBox = HiveService.getBox<Person>('persons');
    final persons = personsBox.values.toList();
    final dateFormat = DateFormat('dd MMM yyyy', 'tr_TR');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.transaction == null ? 'Yeni İşlem Ekle' : 'İşlemi Düzenle',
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
              // Kişi Seçimi (sadece person detail'den gelmiyorsa)
              if (widget.personId == null) ...[
                DropdownButtonFormField<String?>(
                  initialValue: _selectedPersonId,
                  decoration: InputDecoration(
                    labelText: 'Kişi *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    prefixIcon: const Icon(Icons.person),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Kişi seçiniz'),
                    ),
                    ...persons.map((person) {
                      return DropdownMenuItem<String?>(
                        value: person.id,
                        child: Text(person.name),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedPersonId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Kişi seçimi zorunludur';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
              ],

              // İşlem Türü
              Text(
                'İşlem Türü',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Alacak'),
                      selected: _selectedType == DebtType.alacak,
                      onSelected: (selected) {
                        setState(() {
                          _selectedType = DebtType.alacak;
                        });
                      },
                      selectedColor: Colors.green,
                      labelStyle: TextStyle(
                        color: _selectedType == DebtType.alacak
                            ? Colors.white
                            : Colors.black87,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Borç'),
                      selected: _selectedType == DebtType.borc,
                      onSelected: (selected) {
                        setState(() {
                          _selectedType = DebtType.borc;
                        });
                      },
                      selectedColor: Colors.red,
                      labelStyle: TextStyle(
                        color: _selectedType == DebtType.borc
                            ? Colors.white
                            : Colors.black87,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // Tarih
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
                          dateFormat.format(_selectedDate),
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Tutar
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Tutar *',
                  hintText: '5.000',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.attach_money),
                  suffixText: '₺',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: TextStyle(fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tutar zorunludur';
                  }
                  final amount = _parseAmount(value);
                  if (amount <= 0) {
                    return 'Geçerli bir tutar giriniz';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Not
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Not',
                  hintText: 'İşlem açıklaması',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.note),
                ),
                maxLines: 3,
                style: TextStyle(fontSize: 16.sp),
              ),
              SizedBox(height: 32.h),

              // Kaydet Butonu
              ElevatedButton(
                onPressed: _saveTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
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
            ],
          ),
        ),
      ),
    );
  }
}


