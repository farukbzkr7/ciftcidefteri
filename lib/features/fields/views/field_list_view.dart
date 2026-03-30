import 'package:cifci_rehberi/core/constants/app_colors.dart';

import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/fields/models/field.dart';
import 'package:cifci_rehberi/features/fields/views/add_field_page.dart';
import 'package:cifci_rehberi/features/fields/views/field_detail_page.dart';
import 'package:cifci_rehberi/features/fields/widgets/field_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FieldListView extends ConsumerStatefulWidget {
  const FieldListView({super.key});

  @override
  ConsumerState<FieldListView> createState() => _FieldListViewState();
}

class _FieldListViewState extends ConsumerState<FieldListView> {
  @override
  Widget build(BuildContext context) {
    final fieldsBox = HiveService.getBox<Field>('fields');
    final fields = fieldsBox.values.toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Tarlalar',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      body: fields.isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(40.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.agriculture,
                      size: 80.sp,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Henüz tarla eklenmemiş',
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Yeni tarla eklemek için + butonuna basın',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: fields.length,
                itemBuilder: (context, index) {
                  final field = fields[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: FieldCard(
                      field: field,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                FieldDetailPage(fieldId: field.id),
                          ),
                        ).then((_) => setState(() {}));
                      },
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddFieldPage(),
            ),
          );
        },
        backgroundColor: AppColors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
