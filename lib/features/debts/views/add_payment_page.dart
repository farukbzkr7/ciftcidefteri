import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
import 'package:cifci_rehberi/features/debts/models/payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:cifci_rehberi/core/utils/number_text_input_formatter.dart';

class AddPaymentPage extends StatefulWidget {
  final DebtTransaction transaction;

  const AddPaymentPage({
    super.key,
    required this.transaction,
  });

  @override
  State<AddPaymentPage> createState() => _AddPaymentPageState();
}

class _AddPaymentPageState extends State<AddPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

  Widget _summaryCell({
    required String title,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Kalan tutarı hesapla
    final paymentsBox = HiveService.getBox<Payment>('payments');
    final payments = paymentsBox.values
        .where((p) => p.transactionId == widget.transaction.id)
        .toList();
    final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);
    final remainingAmount = widget.transaction.amount - totalPaid;
    
    // Kalan tutarı hint olarak göster
    if (remainingAmount > 0) {
      _amountController.text = currencyFormat.format(remainingAmount).replaceAll('₺', '').trim();
    }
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

  void _savePayment() {
    if (_formKey.currentState!.validate()) {
      // Tutarı parse et (nokta ve virgül temizle)
      final amountText = _amountController.text.replaceAll('.', '').replaceAll(',', '.');
      final amount = double.tryParse(amountText);
      
      if (amount == null || amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Geçerli bir tutar giriniz'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Kalan tutarı kontrol et
      final paymentsBox = HiveService.getBox<Payment>('payments');
      final payments = paymentsBox.values
          .where((p) => p.transactionId == widget.transaction.id)
          .toList();
      final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);
      final remainingAmount = widget.transaction.amount - totalPaid;

      if (amount > remainingAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ödeme tutarı kalan tutardan (${currencyFormat.format(remainingAmount)}) fazla olamaz'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Ödemeyi kaydet
      final payment = Payment(
        id: const Uuid().v4(),
        transactionId: widget.transaction.id,
        amount: amount,
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      paymentsBox.put(payment.id, payment);

      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ödeme kaydedildi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kalan tutarı hesapla
    final paymentsBox = HiveService.getBox<Payment>('payments');
    final payments = paymentsBox.values
        .where((p) => p.transactionId == widget.transaction.id)
        .toList();
    final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);
    final remainingAmount = widget.transaction.amount - totalPaid;
    final isAlacak = widget.transaction.type == DebtType.alacak;
    final typeColor = isAlacak ? Colors.green : Colors.red;
    final typeLabel = isAlacak ? 'Alacak' : 'Borç';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödeme Ekle'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // İşlem bilgisi (Toplam -> Ödenen -> Kalan)
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: typeColor.withValues(alpha: 0.20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                          child: Text(
                            typeLabel,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: typeColor,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Ödeme Özeti',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _summaryCell(
                            title: typeLabel,
                            value:
                                '${currencyFormat.format(widget.transaction.amount)}',
                            color: typeColor,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36.h,
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                        Expanded(
                          child: _summaryCell(
                            title: 'Ödenen',
                            value: '${currencyFormat.format(totalPaid)}',
                            color: Colors.blue,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36.h,
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                        Expanded(
                          child: _summaryCell(
                            title: 'Kalan',
                            value: '${currencyFormat.format(remainingAmount)}',
                            color: Colors.orange[800] ?? Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    if (remainingAmount <= 0) ...[
                      SizedBox(height: 8.h),
                      Text(
                        'Bu işlem tamamen kapanmış görünüyor.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Tutar
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Ödeme Tutarı *',
                  hintText: '5.000',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  NumberTextInputFormatter(),
                ],
                style: TextStyle(fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tutar giriniz';
                  }
                  final amountText = value.replaceAll('.', '').replaceAll(',', '.');
                  final amount = double.tryParse(amountText);
                  if (amount == null || amount <= 0) {
                    return 'Geçerli bir tutar giriniz';
                  }
                  if (amount > remainingAmount) {
                    return 'Kalan tutardan fazla olamaz';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Tarih
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Ödeme Tarihi *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    DateFormat('dd MMMM yyyy', 'tr_TR').format(_selectedDate),
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Not
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Not (İsteğe bağlı)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.note),
                ),
                maxLines: 3,
                style: TextStyle(fontSize: 16.sp),
              ),
              SizedBox(height: 32.h),

              // Kaydet butonu
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _savePayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Ödemeyi Kaydet',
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
    );
  }
}


