import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
import 'package:cifci_rehberi/features/debts/models/payment.dart';
import 'package:cifci_rehberi/features/debts/views/add_edit_person_page.dart';
import 'package:cifci_rehberi/features/debts/views/person_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class PersonListView extends ConsumerStatefulWidget {
  const PersonListView({super.key});

  @override
  ConsumerState<PersonListView> createState() => _PersonListViewState();
}

class _PersonListViewState extends ConsumerState<PersonListView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final currencyFormat = NumberFormat('#,##0', 'en_US');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Kişinin borç ve alacak tutarlarını hesapla (ödemeler dahil)
  Map<String, double> _getBalances(String personId) {
    final transactionsBox =
        HiveService.getBox<DebtTransaction>('debt_transactions');
    final paymentsBox = HiveService.getBox<Payment>('payments');

    final transactions =
        transactionsBox.values.where((t) => t.personId == personId).toList();

    double totalAlacak = 0;
    double totalBorc = 0;
    double paidAlacak = 0; // Ödenen alacaklar
    double paidBorc = 0; // Yapılan ödemeler (borçlar için)

    for (final transaction in transactions) {
      // Bu işleme yapılan ödemeleri hesapla
      final payments = paymentsBox.values
          .where((p) => p.transactionId == transaction.id)
          .toList();
      final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);

      if (transaction.type == DebtType.alacak) {
        totalAlacak += transaction.amount;
        paidAlacak += totalPaid;
      } else {
        totalBorc += transaction.amount;
        paidBorc += totalPaid;
      }
    }

    // Kalan tutarlar
    final remainingAlacak = totalAlacak - paidAlacak;
    final remainingBorc = totalBorc - paidBorc;
    final netBalance = remainingAlacak - remainingBorc;

    return {
      'totalAlacak': totalAlacak,
      'totalBorc': totalBorc,
      'paidAlacak': paidAlacak,
      'paidBorc': paidBorc,
      'remainingAlacak': remainingAlacak,
      'remainingBorc': remainingBorc,
      'netBalance': netBalance,
    };
  }

  List<Person> _getFilteredPersons(int tabIndex) {
    final personsBox = HiveService.getBox<Person>('persons');
    final allPersons = personsBox.values.toList();

    // Tab'a göre filtrele
    final filteredByTab = allPersons.where((person) {
      final balances = _getBalances(person.id);
      final remainingAlacak = balances['remainingAlacak'] ?? 0;
      final remainingBorc = balances['remainingBorc'] ?? 0;
      final totalAlacak = balances['totalAlacak'] ?? 0;
      final totalBorc = balances['totalBorc'] ?? 0;

      if (tabIndex == 0) {
        // Tümü: Tüm kişileri göster
        return true;
      } else if (tabIndex == 1) {
        // Borçlular: Bizim borçlu olduklarımız (kalan borç > 0)
        // Eğer kişinin hiç işlemi yoksa gösterme, sadece Tümü'nde görünsün
        if (totalAlacak == 0 && totalBorc == 0) {
          return false;
        }
        return remainingBorc > 0;
      } else {
        // Alacaklılar: Bize borçlu olanlar (kalan alacak > 0)
        // Eğer kişinin hiç işlemi yoksa gösterme, sadece Tümü'nde görünsün
        if (totalAlacak == 0 && totalBorc == 0) {
          return false;
        }
        return remainingAlacak > 0;
      }
    }).toList();

    // Arama filtresi
    final searchQuery = _searchController.text.toLowerCase().trim();
    if (searchQuery.isEmpty) {
      filteredByTab.sort((a, b) => a.name.compareTo(b.name));
      return filteredByTab;
    }

    final filteredBySearch = filteredByTab.where((person) {
      return person.name.toLowerCase().contains(searchQuery) ||
          (person.phone != null &&
              person.phone!.toLowerCase().contains(searchQuery));
    }).toList();

    filteredBySearch.sort((a, b) => a.name.compareTo(b.name));
    return filteredBySearch;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Borç Defteri',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.green,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.green,
          labelStyle: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.normal,
          ),
          tabs: const [
            Tab(text: 'Tümü'),
            Tab(text: 'Borçlular'),
            Tab(text: 'Alacaklılar'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Arama çubuğu
          Container(
            padding: EdgeInsets.all(16.w),
            color: Colors.grey[50],
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'İsim veya telefon ile ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          // Liste
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPersonList(0), // Tümü
                _buildPersonList(1), // Borçlular
                _buildPersonList(2), // Alacaklılar
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditPersonPage(),
            ),
          );
        },
        backgroundColor: AppColors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPersonList(int tabIndex) {
    final filteredPersons = _getFilteredPersons(tabIndex);

    if (filteredPersons.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(40.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 80.sp,
                color: Colors.grey[400],
              ),
              SizedBox(height: 24.h),
              Text(
                'Henüz kişi eklenmemiş',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Yeni kişi eklemek için + butonuna basın',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {});
      },
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: filteredPersons.length,
        itemBuilder: (context, index) {
          final person = filteredPersons[index];
          final balances = _getBalances(person.id);
          return _PersonCard(
            person: person,
            balances: balances,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PersonDetailPage(personId: person.id),
                ),
              );
              if (result == true) {
                setState(() {});
              }
            },
          );
        },
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final Person person;
  final Map<String, double> balances;
  final VoidCallback onTap;

  const _PersonCard({
    required this.person,
    required this.balances,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0', 'en_US');
    final netBalance = balances['netBalance'] ?? 0;
    final remainingAlacak = balances['remainingAlacak'] ?? 0;
    final remainingBorc = balances['remainingBorc'] ?? 0;
    final isPositive = netBalance > 0;
    final isNegative = netBalance < 0;
    final color =
        isPositive ? Colors.green : (isNegative ? Colors.red : Colors.grey);

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.05),
                color.withValues(alpha: 0.02),
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  width: 64.w,
                  height: 64.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        color.withValues(alpha: 0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 32.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (person.phone != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          person.phone!,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      SizedBox(height: 8.h),
                      // Borç ve Alacak tutarları
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 4.h,
                        children: [
                          if (remainingAlacak > 0)
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                'Alacak: ${currencyFormat.format(remainingAlacak.toInt())} ₺',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (remainingBorc > 0)
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                'Borç: ${currencyFormat.format(remainingBorc.toInt())} ₺',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (remainingAlacak == 0 && remainingBorc == 0)
                            Text(
                              'Ödeme tamamlandı',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.grey[500],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${currencyFormat.format(netBalance.abs().toInt())} ₺',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      textAlign: TextAlign.end,
                    ),
                    SizedBox(height: 4.h),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.grey[400],
                      size: 20.sp,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
