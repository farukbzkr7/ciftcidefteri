import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

class AddEditPersonPage extends StatefulWidget {
  final Person? person;

  const AddEditPersonPage({
    super.key,
    this.person,
  });

  @override
  State<AddEditPersonPage> createState() => _AddEditPersonPageState();
}

class _AddEditPersonPageState extends State<AddEditPersonPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.person != null) {
      _nameController.text = widget.person!.name;
      _phoneController.text = widget.person!.phone ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _savePerson() {
    if (_formKey.currentState!.validate()) {
      final person = Person(
        id: widget.person?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        // Notlar kişi detay sayfasından yönetiliyor; mevcut notu koru.
        note: widget.person?.note,
      );

      final personsBox = HiveService.getBox<Person>('persons');
      personsBox.put(person.id, person);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.person == null
              ? 'Kişi başarıyla eklendi'
              : 'Kişi güncellendi'),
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
          widget.person == null ? 'Yeni Kişi Ekle' : 'Kişiyi Düzenle',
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
              // İsim
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'İsim *',
                  hintText: 'Örn: Ahmet Yılmaz',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                style: TextStyle(fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'İsim zorunludur';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Telefon
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Telefon',
                  hintText: 'Örn: 0532 123 45 67',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                style: TextStyle(fontSize: 16.sp),
              ),
              SizedBox(height: 16.h),
              SizedBox(height: 32.h),

              // Kaydet Butonu
              ElevatedButton(
                onPressed: _savePerson,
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


