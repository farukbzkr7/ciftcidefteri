import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/core/services/version_check_service.dart';

import 'package:cifci_rehberi/features/debts/models/debt.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/payment.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'package:cifci_rehberi/features/expenses/models/expense.dart';
import 'package:cifci_rehberi/features/expenses/models/expense_type.dart';
import 'package:cifci_rehberi/features/fields/models/field.dart';
import 'package:cifci_rehberi/features/home/views/about_contact_page.dart';
import 'package:cifci_rehberi/features/home/views/help_faq_page.dart';
import 'package:cifci_rehberi/features/notes/models/note.dart';
import 'package:cifci_rehberi/features/navigation/bottom_navigation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {});
  }

  Future<String> _getAppVersion() async {
    try {
      return await VersionCheckService.getCurrentVersion();
    } catch (e) {
      return '1.1.1';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldsBox = HiveService.getBox<Field>('fields');
    final expensesBox = HiveService.getBox<Expense>('expenses');
    final debtsBox = HiveService.getBox<Debt>('debts');
    final transactionsBox =
        HiveService.getBox<DebtTransaction>('debt_transactions');
    final paymentsBox = HiveService.getBox<Payment>('payments');
    final personsBox = HiveService.getBox<Person>('persons');
    final notesBox = HiveService.getBox<Note>('notes');

    final allFields = fieldsBox.values.toList();
    final allExpenses = expensesBox.values.toList();
    final allDebts = debtsBox.values.toList();
    final allTransactions = transactionsBox.values.toList();
    final allNotes = notesBox.values.toList();

    // Son 3 tarla
    final recentFields =
        allFields.length > 3 ? allFields.sublist(0, 3) : allFields;

    // Son 5 masraf (tarihe göre sıralı)
    final sortedExpenses = List<Expense>.from(allExpenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentExpenses = sortedExpenses.length > 5
        ? sortedExpenses.sublist(0, 5)
        : sortedExpenses;

    // Son 3 borç/alacak (tarihe göre sıralı) - hem eski Debt'ler hem yeni Transaction'lar
    final sortedDebts = List<Debt>.from(allDebts)
      ..sort((a, b) => b.date.compareTo(a.date));
    final sortedTransactions = List<DebtTransaction>.from(allTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    // Tüm işlemleri birleştir ve tarihe göre sırala (en yeni önce)
    final allDebtItems = <Map<String, dynamic>>[];

    // Transaction'ları ekle
    for (final transaction in sortedTransactions) {
      allDebtItems.add({
        'type': 'transaction',
        'data': transaction,
        'date': transaction.date,
      });
    }

    // Eski Debt'leri ekle
    for (final debt in sortedDebts) {
      allDebtItems.add({
        'type': 'debt',
        'data': debt,
        'date': debt.date,
      });
    }

    // Tarihe göre sırala (en yeni önce)
    allDebtItems.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

    // Son 3 tanesini al
    final recentDebtItems =
        allDebtItems.length > 3 ? allDebtItems.sublist(0, 3) : allDebtItems;

    // Bu ay toplam masraf
    final now = DateTime.now();
    final thisMonthExpenses = allExpenses.where((e) {
      return e.date.year == now.year && e.date.month == now.month;
    }).toList();
    final totalExpense =
        thisMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);

    // Toplam borç ve alacak (hem eski Debt hem yeni Transaction)
    double totalDebt = 0;
    double totalReceivable = 0;
    for (final debt in allDebts) {
      if (debt.type == DebtType.borc) {
        totalDebt += debt.amount;
      } else {
        totalReceivable += debt.amount;
      }
    }
    for (final transaction in allTransactions) {
      final payments = paymentsBox.values
          .where((p) => p.transactionId == transaction.id)
          .toList();
      final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);
      final remaining =
          (transaction.amount - totalPaid).clamp(0.0, double.infinity);
      if (transaction.type == DebtType.borc) {
        totalDebt += remaining;
      } else {
        totalReceivable += remaining;
      }
    }

    // Son eklenen not
    Note? lastNote;
    if (allNotes.isNotEmpty) {
      final sortedNotes = List<Note>.from(allNotes)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      lastNote = sortedNotes.first;
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: _buildDrawer(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: Colors.black87),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Text(
          'Özet',
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadData();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Özet Kartları
              _buildSummaryCards(
                  totalExpense, totalDebt, totalReceivable, lastNote),

              SizedBox(height: 16.h),

              SizedBox(height: 24.h),

              // Son Tarlalar
              if (recentFields.isNotEmpty) ...[
                _buildSectionHeader(
                  'Son Tarlalar',
                  Icons.agriculture,
                  AppColors.green,
                  () {
                    ref.read(selectedIndexProvider.notifier).state =
                        1; // Tarlalar
                  },
                ),
                SizedBox(height: 12.h),
                ...recentFields.map((field) => _buildFieldCard(field)),
                SizedBox(height: 24.h),
              ],

              // Son Masraflar
              if (recentExpenses.isNotEmpty) ...[
                _buildSectionHeader(
                  'Son Masraflar',
                  Icons.receipt,
                  Colors.orange,
                  () {
                    ref.read(selectedIndexProvider.notifier).state =
                        2; // Masraflar
                  },
                ),
                SizedBox(height: 12.h),
                ...recentExpenses.map((expense) => _buildExpenseCard(expense)),
                SizedBox(height: 24.h),
              ],

              // Son Borç/Alacaklar
              if (recentDebtItems.isNotEmpty) ...[
                _buildSectionHeader(
                  'Son Borç/Alacaklar',
                  Icons.account_balance_wallet,
                  Colors.blue,
                  () {
                    ref.read(selectedIndexProvider.notifier).state =
                        3; // Borç Defteri
                  },
                ),
                SizedBox(height: 12.h),
                ...recentDebtItems.map((item) {
                  if (item['type'] == 'transaction') {
                    final transaction = item['data'] as DebtTransaction;
                    final person = personsBox.get(transaction.personId);
                    return _buildTransactionCard(
                        transaction, person?.name ?? 'Bilinmeyen');
                  } else {
                    final debt = item['data'] as Debt;
                    return _buildDebtCard(debt);
                  }
                }),
                SizedBox(height: 24.h),
              ],

              // Boş durum
              if (recentFields.isEmpty &&
                  recentExpenses.isEmpty &&
                  recentDebtItems.isEmpty)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.w),
                    child: Column(
                      children: [
                        Icon(Icons.inbox, size: 64.sp, color: Colors.grey[400]),
                        SizedBox(height: 16.h),
                        Text(
                          'Henüz veri eklenmemiş',
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: Colors.grey[600],
                          ),
                        ),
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

  Widget _buildSummaryCards(
    double totalExpense,
    double totalDebt,
    double totalReceivable,
    Note? lastNote,
  ) {
    final currencyFormat =
        NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.receipt,
                title: 'Bu Ay Masraf',
                value: currencyFormat.format(totalExpense),
                color: Colors.orange,
                onTap: () {
                  ref.read(selectedIndexProvider.notifier).state =
                      2; // Masraflar
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.account_balance_wallet,
                title: 'Toplam Borç',
                value: currencyFormat.format(totalDebt),
                color: Colors.red,
                onTap: () {
                  ref.read(selectedIndexProvider.notifier).state =
                      3; // Borç Defteri
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.trending_up,
                title: 'Toplam Alacak',
                value: currencyFormat.format(totalReceivable),
                color: Colors.green,
                onTap: () {
                  ref.read(selectedIndexProvider.notifier).state =
                      3; // Borç Defteri
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.agriculture,
                title: 'Tarla Sayısı',
                value: '${HiveService.getBox<Field>('fields').length}',
                color: AppColors.green,
                onTap: () {
                  ref.read(selectedIndexProvider.notifier).state =
                      1; // Tarlalar
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20.sp),
            SizedBox(width: 8.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onTap,
          child: Text(
            'Tümünü Gör',
            style: TextStyle(
              fontSize: 15.sp,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldCard(Field field) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        leading: Container(
          width: 50.w,
          height: 50.h,
          decoration: BoxDecoration(
            color: AppColors.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(Icons.agriculture, color: AppColors.green, size: 24.sp),
        ),
        title: Text(
          field.name,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (field.cropType != null && field.cropType!.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                'Ürün: ${field.cropType}',
                style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
              ),
            ],
            if (field.plantingDate != null) ...[
              SizedBox(height: 4.h),
              Text(
                'Ekim: ${DateFormat('dd/MM/yyyy').format(field.plantingDate!)}',
                style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
        trailing:
            Icon(Icons.arrow_forward_ios, size: 18.sp, color: Colors.grey),
        onTap: () {
          ref.read(selectedIndexProvider.notifier).state = 1; // Tarlalar
        },
      ),
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    final currencyFormat =
        NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        leading: Container(
          width: 50.w,
          height: 50.h,
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(Icons.receipt, color: Colors.orange, size: 24.sp),
        ),
        title: Text(
          expense.description,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Text(
              '${expense.type.displayName} • ${DateFormat('dd/MM/yyyy').format(expense.date)}',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormat.format(expense.amount),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        onTap: () {
          ref.read(selectedIndexProvider.notifier).state = 2; // Masraflar
        },
      ),
    );
  }

  Widget _buildTransactionCard(DebtTransaction transaction, String personName) {
    final isDebt = transaction.type == DebtType.borc;
    final color = isDebt ? Colors.red : Colors.green;
    final currencyFormat =
        NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
    final paymentsBox = HiveService.getBox<Payment>('payments');
    final payments =
        paymentsBox.values.where((p) => p.transactionId == transaction.id).toList();
    final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);
    final remaining = (transaction.amount - totalPaid).clamp(0.0, double.infinity);

    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        dense: true,
        leading: Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            isDebt ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
            size: 20.sp,
          ),
        ),
        title: Text(
          personName,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Text(
            '${isDebt ? 'Borç' : 'Alacak'} • ${DateFormat('dd/MM/yyyy').format(transaction.date)}',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Text(
          currencyFormat.format(remaining),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        onTap: () {
          ref.read(selectedIndexProvider.notifier).state = 3; // Borç Defteri
        },
      ),
    );
  }

  Widget _buildDebtCard(Debt debt) {
    final isDebt = debt.type == DebtType.borc;
    final color = isDebt ? Colors.red : Colors.green;
    final currencyFormat =
        NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        dense: true,
        leading: Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            isDebt ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
            size: 20.sp,
          ),
        ),
        title: Text(
          debt.personName,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Text(
            '${isDebt ? 'Borç' : 'Alacak'} • ${DateFormat('dd/MM/yyyy').format(debt.date)}',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Text(
          currencyFormat.format(debt.amount),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        onTap: () {
          ref.read(selectedIndexProvider.notifier).state = 3; // Borç Defteri
        },
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Drawer Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20.h,
              bottom: 20.h,
              left: 16.w,
              right: 16.w,
            ),
            decoration: BoxDecoration(
              color: Colors.green,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.agriculture,
                  size: 48.sp,
                  color: Colors.white,
                ),
                SizedBox(height: 12.h),
                Text(
                  'Çiftçi Defteri',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                FutureBuilder<String>(
                  future: _getAppVersion(),
                  builder: (context, snapshot) {
                    return Text(
                      'Versiyon ${snapshot.data ?? '1.1.1'}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white70,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Divider(height: 1.h),
                _buildDrawerItem(
                  context,
                  icon: Icons.help_outline,
                  title: 'Yardım ve S.S.S',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HelpFAQPage(),
                      ),
                    );
                  },
                ),
                Divider(height: 1.h),
                _buildDrawerItem(
                  context,
                  icon: Icons.info_outline,
                  title: 'Hakkımızda / İletişim',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutContactPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.black87, size: 24.sp),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
      onTap: onTap,
    );
  }
}
