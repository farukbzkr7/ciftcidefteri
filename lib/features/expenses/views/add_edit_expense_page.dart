import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/expenses/models/expense.dart';
import 'package:cifci_rehberi/features/expenses/models/expense_type.dart';
import 'package:cifci_rehberi/features/fields/models/field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class AddEditExpensePage extends StatefulWidget {
  final Expense? expense;
  final String? initialFieldId;

  const AddEditExpensePage({
    super.key,
    this.expense,
    this.initialFieldId,
  });

  @override
  State<AddEditExpensePage> createState() => _AddEditExpensePageState();
}

class _AddEditExpensePageState extends State<AddEditExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customTypeController = TextEditingController();

  ExpenseType _selectedType = ExpenseType.mazot;
  DateTime _selectedDate = DateTime.now();
  String? _selectedFieldId;

  String _formatAmount(String value) {
    // Sadece rakamları al
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) return '';

    // Sayıya çevir ve formatla (binlik ayırıcı olarak nokta)
    final number = int.tryParse(digitsOnly) ?? 0;
    final formatted = NumberFormat('#,##0', 'en_US').format(number);
    return formatted;
  }

  double _parseAmount(String value) {
    // Formatlanmış string'den sayıyı çıkar
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(digitsOnly) ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _selectedType = widget.expense!.type;
      _selectedDate = widget.expense!.date;
      _amountController.text =
          _formatAmount(widget.expense!.amount.toStringAsFixed(0));
      _descriptionController.text = widget.expense!.description;
      _selectedFieldId = widget.expense!.fieldId;
      _customTypeController.text = widget.expense!.customType ?? '';
    } else if (widget.initialFieldId != null &&
        widget.initialFieldId!.trim().isNotEmpty) {
      _selectedFieldId = widget.initialFieldId!.trim();
    }

    // Text field değişikliklerini dinle ve formatla
    _amountController.addListener(() {
      final text = _amountController.text;
      final formatted = _formatAmount(text);
      if (text != formatted) {
        _amountController.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _customTypeController.dispose();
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

  void _saveExpense() {
    if (_formKey.currentState!.validate()) {
      final amount = _parseAmount(_amountController.text);
      if (amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Geçerli bir tutar giriniz')),
        );
        return;
      }

      final expense = Expense(
        id: widget.expense?.id ?? const Uuid().v4(),
        type: _selectedType,
        date: _selectedDate,
        amount: amount,
        description: _descriptionController.text.trim(),
        fieldId: _selectedFieldId?.isEmpty ?? true ? null : _selectedFieldId,
        customType: _selectedType == ExpenseType.diger
            ? (_customTypeController.text.trim().isEmpty
                ? null
                : _customTypeController.text.trim())
            : null,
      );

      final expensesBox = HiveService.getBox<Expense>('expenses');
      expensesBox.put(expense.id, expense);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.expense == null
              ? 'Masraf başarıyla eklendi'
              : 'Masraf güncellendi'),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldsBox = HiveService.getBox<Field>('fields');
    final fields = fieldsBox.values.toList();
    final dateFormat = DateFormat('dd MMM yyyy', 'tr_TR');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.expense == null ? 'Yeni Masraf Ekle' : 'Masrafı Düzenle',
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
              // Masraf Türü
              Text(
                'Masraf Türü',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: ExpenseType.values.map((type) {
                  final isSelected = _selectedType == type;
                  return ChoiceChip(
                    label: Text(type.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = type;
                        if (type != ExpenseType.diger) {
                          _customTypeController.clear();
                        }
                      });
                    },
                    selectedColor: AppColors.green,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontSize: 14.sp,
                    ),
                  );
                }).toList(),
              ),
              // Özel tip alanı (sadece "Diğer" seçildiğinde)
              if (_selectedType == ExpenseType.diger) ...[
                SizedBox(height: 16.h),
                TextFormField(
                  controller: _customTypeController,
                  decoration: InputDecoration(
                    labelText: 'Masraf Tipi *',
                    hintText: 'Örn: Kuyu, Sulama, vb.',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    prefixIcon: const Icon(Icons.category),
                  ),
                  style: TextStyle(fontSize: 16.sp),
                  validator: (value) {
                    if (_selectedType == ExpenseType.diger &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Lütfen masraf tipini giriniz';
                    }
                    return null;
                  },
                ),
              ],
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

              // Açıklama
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Açıklama *',
                  hintText: 'Masraf açıklaması',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 3,
                style: TextStyle(fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Açıklama zorunludur';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Tarla Seçimi (Opsiyonel)
              if (fields.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  value: _selectedFieldId,
                  decoration: InputDecoration(
                    labelText: 'Tarla (Opsiyonel)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    prefixIcon: const Icon(Icons.agriculture),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Tarla seçilmedi'),
                    ),
                    ...fields.map((field) {
                      return DropdownMenuItem<String>(
                        value: field.id,
                        child: Text(field.name),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedFieldId = value;
                    });
                  },
                ),
                SizedBox(height: 24.h),
              ],

              // Kaydet Butonu
              ElevatedButton(
                onPressed: _saveExpense,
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
