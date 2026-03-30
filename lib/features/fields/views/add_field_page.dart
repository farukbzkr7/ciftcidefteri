import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/fields/models/field.dart';
import 'package:cifci_rehberi/features/fields/views/map_field_selection_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

class AddFieldPage extends StatefulWidget {
  final Field? field;

  const AddFieldPage({
    super.key,
    this.field,
  });

  @override
  State<AddFieldPage> createState() => _AddFieldPageState();
}

class _AddFieldPageState extends State<AddFieldPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _adaController = TextEditingController();
  final _parselController = TextEditingController();
  final _cropTypeController = TextEditingController();
  DateTime? _plantingDate;
  List<Map<String, double>> _polygonCoordinates = [];

  @override
  void initState() {
    super.initState();
    // Eğer düzenleme modundaysa mevcut verileri yükle
    if (widget.field != null) {
      _nameController.text = widget.field!.name;
      _adaController.text = widget.field!.ada ?? '';
      _parselController.text = widget.field!.parsel ?? '';
      _cropTypeController.text = widget.field!.cropType ?? '';
      _plantingDate = widget.field!.plantingDate;
      _polygonCoordinates = widget.field!.polygonCoordinates;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _adaController.dispose();
    _parselController.dispose();
    _cropTypeController.dispose();
    super.dispose();
  }

  Future<void> _selectPlantingDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plantingDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null) {
      setState(() {
        _plantingDate = picked;
      });
    }
  }

  Future<void> _selectLocation() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapFieldSelectionPage(
          initialCoordinates: _polygonCoordinates,
        ),
      ),
    );

    if (result != null && result is List<Map<String, double>>) {
      setState(() {
        _polygonCoordinates = result;
      });
    }
  }

  void _saveField() {
    if (_formKey.currentState!.validate()) {
      final field = Field(
        id: widget.field?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        ada: _adaController.text.trim().isEmpty
            ? null
            : _adaController.text.trim(),
        parsel: _parselController.text.trim().isEmpty
            ? null
            : _parselController.text.trim(),
        cropType: _cropTypeController.text.trim().isEmpty
            ? null
            : _cropTypeController.text.trim(),
        plantingDate: _plantingDate,
        polygonCoordinates: _polygonCoordinates,
      );

      final fieldsBox = HiveService.getBox<Field>('fields');
      fieldsBox.put(field.id, field);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.field == null 
              ? 'Tarla başarıyla eklendi' 
              : 'Tarla başarıyla güncellendi'),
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
          widget.field == null ? 'Yeni Tarla Ekle' : 'Tarlayı Düzenle',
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
              // Tarla Adı
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Tarla Adı *',
                  hintText: 'Örn: Kuzey Tarlası',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.agriculture),
                ),
                style: TextStyle(fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tarla adı zorunludur';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Ada
              TextFormField(
                controller: _adaController,
                decoration: InputDecoration(
                  labelText: 'Ada',
                  hintText: 'Örn: 123',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 16.sp),
              ),
              SizedBox(height: 16.h),

              // Parsel
              TextFormField(
                controller: _parselController,
                decoration: InputDecoration(
                  labelText: 'Parsel',
                  hintText: 'Örn: 45',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 16.sp),
              ),
              SizedBox(height: 16.h),

              // Ürün Türü
              TextFormField(
                controller: _cropTypeController,
                decoration: InputDecoration(
                  labelText: 'Ürün Türü',
                  hintText: 'Örn: Buğday, Mısır',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  prefixIcon: const Icon(Icons.eco),
                ),
                style: TextStyle(fontSize: 16.sp),
              ),
              SizedBox(height: 16.h),

              // Ekim Tarihi
              InkWell(
                onTap: _selectPlantingDate,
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
                          _plantingDate == null
                              ? 'Ekim Tarihi (Opsiyonel)'
                              : 'Ekim: ${_plantingDate!.day}/${_plantingDate!.month}/${_plantingDate!.year}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: _plantingDate == null
                                ? Colors.grey[600]
                                : Colors.black87,
                          ),
                        ),
                      ),
                      if (_plantingDate != null)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _plantingDate = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Konum Seç
              ElevatedButton.icon(
                onPressed: _selectLocation,
                icon: const Icon(Icons.map),
                label: Text(
                  _polygonCoordinates.isEmpty
                      ? 'Konum Seç (Opsiyonel)'
                      : '${_polygonCoordinates.length} Nokta Seçildi',
                  style: TextStyle(fontSize: 16.sp),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              if (_polygonCoordinates.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(
                  'Konum seçildi. Düzenlemek için tekrar tıklayın.',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                TextButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Konumu Kaldır'),
                        content: const Text(
                          'Haritadan seçilen konum tamamen silinsin mi?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Vazgeç'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: const Text('Kaldır'),
                          ),
                        ],
                      ),
                    );

                    if (ok != true) return;
                    setState(() {
                      _polygonCoordinates = [];
                    });
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Konumu kaldır'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red[600],
                  ),
                ),
              ],
              SizedBox(height: 32.h),

              // Kaydet Butonu
              ElevatedButton(
                onPressed: _saveField,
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


