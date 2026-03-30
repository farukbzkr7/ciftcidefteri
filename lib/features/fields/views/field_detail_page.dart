import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/expenses/models/expense.dart';
import 'package:cifci_rehberi/features/expenses/models/expense_type.dart';
import 'package:cifci_rehberi/features/expenses/views/add_edit_expense_page.dart';
import 'package:cifci_rehberi/features/fields/models/field.dart';
import 'package:cifci_rehberi/features/fields/models/field_note.dart';
import 'package:cifci_rehberi/features/fields/views/add_field_note_page.dart';
import 'package:cifci_rehberi/features/fields/views/add_field_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

class FieldDetailPage extends StatefulWidget {
  final String fieldId;

  const FieldDetailPage({
    super.key,
    required this.fieldId,
  });

  @override
  State<FieldDetailPage> createState() => _FieldDetailPageState();
}

class _FieldDetailPageState extends State<FieldDetailPage> {
  Field? _field;

  @override
  void initState() {
    super.initState();
    _loadField();
  }

  void _loadField() {
    final fieldsBox = HiveService.getBox<Field>('fields');
    _field = fieldsBox.get(widget.fieldId);
    setState(() {});
  }

  List<Expense> _getFieldExpenses() {
    if (_field == null) return [];
    final expensesBox = HiveService.getBox<Expense>('expenses');
    return expensesBox.values
        .where((expense) => expense.fieldId == _field!.id)
        .toList();
  }

  List<FieldNote> _getFieldNotes() {
    if (_field == null) return [];
    final notesBox = HiveService.getBox<FieldNote>('field_notes');
    final notes = notesBox.values
        .where((note) => note.fieldId == _field!.id)
        .toList();
    // En son eklenen en üstte
    notes.sort((a, b) => b.date.compareTo(a.date));
    return notes;
  }

  double _getTotalExpenses() {
    return _getFieldExpenses().fold(0.0, (sum, expense) => sum + expense.amount);
  }

  Future<void> _confirmAndDeleteField() async {
    if (_field == null) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tarlayı Sil'),
          content: Text(
            '"${_field!.name}" tarlasını silmek istediğine emin misin?\n\n'
            'Bu tarlaya bağlı notlar ve masraflar da silinecek.',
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
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    final fieldId = _field!.id;
    final fieldsBox = HiveService.getBox<Field>('fields');
    final notesBox = HiveService.getBox<FieldNote>('field_notes');
    final expensesBox = HiveService.getBox<Expense>('expenses');

    // Bağlı notlar
    final noteKeysToDelete = <dynamic>[];
    for (final entry in notesBox.toMap().entries) {
      final note = entry.value;
      if (note.fieldId == fieldId) noteKeysToDelete.add(entry.key);
    }
    await notesBox.deleteAll(noteKeysToDelete);

    // Bağlı masraflar
    final expenseKeysToDelete = <dynamic>[];
    for (final entry in expensesBox.toMap().entries) {
      final expense = entry.value;
      if (expense.fieldId == fieldId) expenseKeysToDelete.add(entry.key);
    }
    await expensesBox.deleteAll(expenseKeysToDelete);

    // Tarla
    await fieldsBox.delete(fieldId);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  void _deleteNote(String noteId) {
    final notesBox = HiveService.getBox<FieldNote>('field_notes');
    notesBox.delete(noteId);
    _loadField();
  }

  Future<void> _quickEditFieldNote(FieldNote note) async {
    final controller = TextEditingController(text: note.note);

    final updatedText = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 16.w,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16.w,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Notu Düzenle',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: controller,
                minLines: 1,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Not',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('İptal'),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final text = controller.text.trim();
                        if (text.isEmpty) return;
                        Navigator.pop(context, text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (updatedText == null) return;
    final notesBox = HiveService.getBox<FieldNote>('field_notes');
    final updated = FieldNote(
      id: note.id,
      fieldId: note.fieldId,
      date: note.date,
      note: updatedText,
    );
    notesBox.put(updated.id, updated);
    _loadField();
  }

  @override
  Widget build(BuildContext context) {
    if (_field == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Tarla Detayı'),
        ),
        body: const Center(child: Text('Tarla bulunamadı')),
      );
    }

    final expenses = _getFieldExpenses();
    final notes = _getFieldNotes();
    final totalExpenses = _getTotalExpenses();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _field!.name,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmAndDeleteField,
            tooltip: 'Sil',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddFieldPage(field: _field),
                ),
              );
              if (result == true) {
                _loadField();
              }
            },
            tooltip: 'Düzenle',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadField();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarla Bilgileri - Modern Kart
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.green.withValues(alpha: 0.1),
                      AppColors.green.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.green.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.agriculture,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tarla Bilgileri',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  _field!.name,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      if (_field!.ada != null || _field!.parsel != null)
                        _buildModernInfoRow(
                          Icons.location_on,
                          'Ada / Parsel',
                          '${_field!.ada ?? '-'} / ${_field!.parsel ?? '-'}',
                          Colors.blue,
                        ),
                      if (_field!.cropType != null && _field!.cropType!.isNotEmpty)
                        _buildModernInfoRow(
                          Icons.eco,
                          'Ürün Türü',
                          _field!.cropType!,
                          AppColors.green,
                        ),
                      if (_field!.plantingDate != null)
                        _buildModernInfoRow(
                          Icons.calendar_today,
                          'Ekim Tarihi',
                          DateFormat('dd MMMM yyyy', 'tr_TR').format(_field!.plantingDate!),
                          Colors.orange,
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Konum
              if (_field!.polygonCoordinates.isNotEmpty) ...[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(16.r),
                              topRight: Radius.circular(16.r),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.map,
                                color: AppColors.green,
                                size: 24.sp,
                              ),
                              SizedBox(width: 12.w),
                              Text(
                                'Konum',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const Spacer(),
                              if (_field!.ada != null || _field!.parsel != null)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.green.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(999.r),
                                  ),
                                  child: Text(
                                    'Ada ${_field!.ada ?? '-'} • Parsel ${_field!.parsel ?? '-'}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 250.h,
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                _field!.polygonCoordinates.first['lat']!,
                                _field!.polygonCoordinates.first['lng']!,
                              ),
                              zoom: 15,
                            ),
                            mapType: MapType.satellite,
                            onMapCreated: (GoogleMapController controller) {
                              // Harita yüklendi
                            },
                            polygons: {
                              Polygon(
                                polygonId: const PolygonId('field_polygon'),
                                points: _field!.polygonCoordinates
                                    .map((coord) => LatLng(
                                          coord['lat']!,
                                          coord['lng']!,
                                        ))
                                    .toList(),
                                strokeColor: Colors.green,
                                strokeWidth: 3,
                                fillColor: Colors.green.withValues(alpha: 0.2),
                              ),
                            },
                            markers: _field!.polygonCoordinates
                                .asMap()
                                .entries
                                .map((entry) => Marker(
                                      markerId: MarkerId('point_${entry.key}'),
                                      position: LatLng(
                                        entry.value['lat']!,
                                        entry.value['lng']!,
                                      ),
                                    ))
                                .toSet(),
                            myLocationButtonEnabled: false,
                            zoomControlsEnabled: true,
                            compassEnabled: true,
                            mapToolbarEnabled: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
              ],

              // Notlar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: AppColors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Icon(
                              Icons.note,
                              color: AppColors.green,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'Notlar',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.add, color: Colors.white),
                              onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddFieldNotePage(
                                    fieldId: widget.fieldId,
                                  ),
                                ),
                              );
                              if (result == true) {
                                _loadField();
                              }
                            },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      if (notes.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Text(
                            'Henüz not eklenmemiş',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        )
                      else
                        ...notes.map((note) => _buildLedgerNoteLine(note)),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Masraflar (en altta)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Icon(
                              Icons.receipt_long,
                              color: Colors.orange,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tarla Masrafları',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Toplam: ${NumberFormat('#,##0', 'en_US').format(totalExpenses.toInt())} ₺',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.add, color: Colors.white),
                              tooltip: 'Masraf ekle',
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddEditExpensePage(
                                      initialFieldId: _field!.id,
                                    ),
                                  ),
                                );
                                if (result == true) _loadField();
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      if (expenses.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Text(
                            'Henüz masraf eklenmemiş',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        )
                      else
                        ...expenses.map((expense) => Container(
                              margin: EdgeInsets.only(bottom: 12.h),
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: Colors.grey[200]!,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8.w),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Icon(
                                      Icons.receipt,
                                      color: Colors.orange,
                                      size: 20.sp,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          expense.customType ?? expense.type.displayName,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          expense.description,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          DateFormat('dd MMM yyyy', 'tr_TR')
                                              .format(expense.date),
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${NumberFormat('#,##0', 'en_US').format(expense.amount.toInt())} ₺',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernInfoRow(
      IconData icon, String label, String value, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(7.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              icon,
              color: color,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerNoteLine(FieldNote note) {
    final dateStr = DateFormat('dd.MM.yyyy', 'tr_TR').format(note.date);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _quickEditFieldNote(note),
              borderRadius: BorderRadius.circular(12.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: AppColors.green.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(99.r),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateStr,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          note.note,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.black87,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddFieldNotePage(
                      fieldId: widget.fieldId,
                      noteId: note.id,
                    ),
                  ),
                );
                if (result == true) _loadField();
              } else if (value == 'delete') {
                _deleteNote(note.id);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Düzenle')),
              PopupMenuItem(value: 'delete', child: Text('Sil')),
            ],
          ),
        ],
      ),
    );
  }
}

