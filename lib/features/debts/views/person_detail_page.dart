import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:cifci_rehberi/core/services/hive_service.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
import 'package:cifci_rehberi/features/debts/models/payment.dart';
import 'package:cifci_rehberi/features/debts/views/add_edit_person_page.dart';
import 'package:cifci_rehberi/features/debts/views/add_edit_transaction_page.dart';
import 'package:cifci_rehberi/features/debts/views/add_payment_page.dart';
import 'package:cifci_rehberi/features/debts/views/add_person_notes_page.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class _LedgerNoteEntry {
  const _LedgerNoteEntry({
    required this.date,
    required this.text,
    required this.tone,
  });

  final DateTime? date;
  final String text;
  final _QuickNoteTone tone;
}

enum _QuickNoteTone { normal, alacak, borc }

enum _LedgerItemType { note, transaction }

class _LedgerItem {
  const _LedgerItem.note({
    required this.sortDate,
    required this.noteLine,
    required this.entry,
  })  : type = _LedgerItemType.note,
        transaction = null;

  const _LedgerItem.transaction({
    required this.sortDate,
    required this.transaction,
  })  : type = _LedgerItemType.transaction,
        noteLine = null,
        entry = null;

  final _LedgerItemType type;
  final DateTime sortDate;
  final String? noteLine; // Person.note içindeki tam satır (silme için)
  final _LedgerNoteEntry? entry;
  final DebtTransaction? transaction;
}

class PersonDetailPage extends StatefulWidget {
  final String personId;

  const PersonDetailPage({
    super.key,
    required this.personId,
  });

  @override
  State<PersonDetailPage> createState() => _PersonDetailPageState();
}

class _PersonDetailPageState extends State<PersonDetailPage> {
  Person? _person;
  final currencyFormat = NumberFormat('#,##0', 'en_US');
  final dateFormat = DateFormat('dd MMM yyyy', 'tr_TR');
  bool _hasChanges = false;
  static const String _brToken = '||BR||';
  _QuickNoteTone _quickNoteTone = _QuickNoteTone.normal;

  String _toneMarker(_QuickNoteTone tone) {
    switch (tone) {
      case _QuickNoteTone.alacak:
        return 'ALACAK|';
      case _QuickNoteTone.borc:
        return 'BORC|';
      case _QuickNoteTone.normal:
        return 'NORMAL|';
    }
  }

  _QuickNoteTone _toneFromPayload(String payload) {
    final trimmed = payload.trim();
    if (trimmed.startsWith('COLOR1|')) return _QuickNoteTone.alacak;
    if (trimmed.startsWith('COLOR2|')) return _QuickNoteTone.borc;
    if (trimmed.startsWith('COLOR3|')) return _QuickNoteTone.normal;
    if (trimmed.startsWith('ALACAK|')) return _QuickNoteTone.alacak;
    if (trimmed.startsWith('BORC|')) return _QuickNoteTone.borc;
    return _QuickNoteTone.normal;
  }

  String _stripToneMarker(String payload) {
    final trimmed = payload.trim();
    if (trimmed.startsWith('COLOR1|')) {
      return trimmed.substring('COLOR1|'.length);
    }
    if (trimmed.startsWith('COLOR2|')) {
      return trimmed.substring('COLOR2|'.length);
    }
    if (trimmed.startsWith('COLOR3|')) {
      return trimmed.substring('COLOR3|'.length);
    }
    if (trimmed.startsWith('ALACAK|')) {
      return trimmed.substring('ALACAK|'.length);
    }
    if (trimmed.startsWith('BORC|')) {
      return trimmed.substring('BORC|'.length);
    }
    if (trimmed.startsWith('NORMAL|')) {
      return trimmed.substring('NORMAL|'.length);
    }
    return trimmed;
  }

  Color _toneColor(_QuickNoteTone tone) {
    switch (tone) {
      case _QuickNoteTone.alacak:
        return Colors.red;
      case _QuickNoteTone.borc:
        return Colors.green;
      case _QuickNoteTone.normal:
        return Colors.orange[700] ?? Colors.orange;
    }
  }

  String _noteRefFromLine(String noteLine) {
    return base64Url.encode(utf8.encode(noteLine.trim()));
  }

  String? _extractNoteRefMarker(String? note) {
    if (note == null) return null;
    final match =
        RegExp(r'^\[\[NREF:([A-Za-z0-9_\-=\+\/]+)\]\]').firstMatch(note);
    return match?.group(1);
  }

  Map<String, double> _linkedTotalsForNoteLine(String noteLine) {
    final targetRef = _noteRefFromLine(noteLine);
    final transactions = _getTransactions();
    final paymentsBox = HiveService.getBox<Payment>('payments');
    double alacak = 0;
    double borc = 0;

    for (final t in transactions) {
      final ref = _extractNoteRefMarker(t.note);
      if (ref != targetRef) continue;
      final paid = paymentsBox.values
          .where((p) => p.transactionId == t.id)
          .fold(0.0, (sum, p) => sum + p.amount);
      final remaining = (t.amount - paid) < 0 ? 0.0 : (t.amount - paid);
      if (t.type == DebtType.alacak) {
        alacak += remaining;
      } else {
        borc += remaining;
      }
    }
    return {'alacak': alacak, 'borc': borc};
  }

  Future<void> _callPerson() async {
    final phone = _person?.phone?.trim();
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    final ok = await launchUrl(uri);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Arama başlatılamadı.')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPerson();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _loadPerson() {
    final personsBox = HiveService.getBox<Person>('persons');
    _person = personsBox.get(widget.personId);
    setState(() {});
  }

  List<_LedgerItem> _buildUnifiedLedgerItems(List<DebtTransaction> transactions) {
    final items = <_LedgerItem>[];

    // Notlar (Person.note) -> satır satır
    final raw = _person?.note?.trim();
    if (raw != null && raw.isNotEmpty) {
      final lines = raw
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      for (final line in lines) {
        DateTime? dt;
        String text = line;
        _QuickNoteTone tone = _QuickNoteTone.normal;
        final dashIdx = line.indexOf(' - ');
        if (dashIdx > 0) {
          final maybeDate = line.substring(0, dashIdx).trim();
          final rest = line.substring(dashIdx + 3).trim();
          try {
            dt = DateFormat('dd.MM.yyyy', 'tr_TR').parseStrict(maybeDate);
            tone = _toneFromPayload(rest);
            text = _stripToneMarker(rest).replaceAll(_brToken, '\n');
          } catch (_) {
            // ignore parse error
          }
        }
        items.add(
          _LedgerItem.note(
            sortDate: dt ?? DateTime.fromMillisecondsSinceEpoch(0),
            noteLine: line,
            entry: _LedgerNoteEntry(date: dt, text: text, tone: tone),
          ),
        );
      }
    }

    // İşlemler
    for (final t in transactions) {
      items.add(_LedgerItem.transaction(sortDate: t.date, transaction: t));
    }

    // En yeni en üstte
    items.sort((a, b) => b.sortDate.compareTo(a.sortDate));
    return items;
  }

  Future<void> _deleteNoteLine(String noteLine) async {
    if (_person == null) return;
    final raw = _person!.note?.trim();
    if (raw == null || raw.isEmpty) return;

    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final idx = lines.indexWhere((l) => l == noteLine.trim());
    if (idx < 0) return;
    lines.removeAt(idx);

    final next = lines.join('\n').trim();
    final updated = Person(
      id: _person!.id,
      name: _person!.name,
      phone: _person!.phone,
      note: next.isEmpty ? null : next,
    );
    HiveService.getBox<Person>('persons').put(updated.id, updated);
    _hasChanges = true;
    _loadPerson();
  }

  Future<void> _quickEditPersonNote(_LedgerItem item) async {
    if (item.noteLine == null || item.entry == null) return;
    final noteLine = item.noteLine!;
    final entry = item.entry!;

    final controller = TextEditingController(text: entry.text);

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
                maxLines: 8,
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
    if (_person == null) return;
    final raw = _person!.note?.trim();
    if (raw == null || raw.isEmpty) return;

    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final idx = lines.indexWhere((l) => l == noteLine.trim());
    if (idx < 0) return;

    final dashIdx = noteLine.indexOf(' - ');
    if (dashIdx <= 0) return;
    final datePart = noteLine.substring(0, dashIdx).trim();

    final normalizedText = updatedText
        .trim()
        // depolamada newline'ı token'a çeviriyoruz ki kart tek blok olsun
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\n', _brToken);

    final updatedLine =
        '$datePart - ${_toneMarker(entry.tone)}$normalizedText';

    lines[idx] = updatedLine;

    final updated = Person(
      id: _person!.id,
      name: _person!.name,
      phone: _person!.phone,
      note: lines.join('\n').trim(),
    );
    HiveService.getBox<Person>('persons').put(updated.id, updated);
    _hasChanges = true;
    _loadPerson();
  }

  Widget _buildQuickNoteComposer() {
    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddPersonNotesPage(
              personId: widget.personId,
              initialToneMarker: _toneMarker(_quickNoteTone),
            ),
          ),
        );

        if (result == true && mounted) {
          _hasChanges = true;
          _loadPerson();
        }
      },
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.green.withValues(alpha: 0.12),
              AppColors.green.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: AppColors.green.withValues(alpha: 0.30),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.add,
                color: Colors.white,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Not ekle',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Hizmet kaydı veya kısa açıklama ekle',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.green,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetSummaryCard({
    required double remainingAlacak,
    required double remainingBorc,
    required double netBalance,
  }) {
    final isPositive = netBalance > 0;
    final isNegative = netBalance < 0;
    final netColor =
        isPositive ? Colors.green : (isNegative ? Colors.red : Colors.grey);

    final netTitle = netBalance == 0
        ? 'Ödeme Tamamlandı'
        : (isPositive ? 'Bize Borçlu' : 'Biz Borçluyuz');

    final remainingAlacakColor = remainingAlacak > 0 ? Colors.green : Colors.grey;
    final remainingBorcColor = remainingBorc > 0 ? Colors.red : Colors.grey;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            netColor.withValues(alpha: 0.18),
            netColor.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: netColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    netTitle,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: netColor == Colors.grey ? Colors.black54 : netColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${currencyFormat.format(netBalance.abs().toInt())} ₺',
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.bold,
                      color: netColor == Colors.grey ? Colors.black87 : netColor,
                    ),
                  ),
                ],
              ),
              Icon(
                isPositive
                    ? Icons.arrow_downward
                    : (isNegative ? Icons.arrow_upward : Icons.check_circle),
                size: 36.sp,
                color: netColor == Colors.grey ? Colors.grey[600] : netColor,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14.r),
                    border:
                        Border.all(color: remainingAlacakColor.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kalan Alacak',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${currencyFormat.format(remainingAlacak.toInt())} ₺',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: remainingAlacakColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14.r),
                    border:
                        Border.all(color: remainingBorcColor.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kalan Borç',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${currencyFormat.format(remainingBorc.toInt())} ₺',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: remainingBorcColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoteLedgerRow(_LedgerItem item) {
    final entry = item.entry!;
    final dateStr = entry.date == null
        ? DateFormat('dd.MM.yyyy', 'tr_TR').format(DateTime.now())
        : DateFormat('dd.MM.yyyy', 'tr_TR').format(entry.date!);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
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
              onTap: () => _quickEditPersonNote(item),
              borderRadius: BorderRadius.circular(12.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: _toneColor(entry.tone).withValues(alpha: 0.85),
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
                          entry.text,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.black87,
                            height: 1.35,
                          ),
                        ),
                        if (item.noteLine != null) ...[
                          SizedBox(height: 6.h),
                          Builder(
                            builder: (context) {
                              final linked = _linkedTotalsForNoteLine(item.noteLine!);
                              final linkedAlacak = linked['alacak'] ?? 0;
                              final linkedBorc = linked['borc'] ?? 0;
                              if (linkedAlacak <= 0 && linkedBorc <= 0) {
                                return const SizedBox.shrink();
                              }
                              return Wrap(
                                spacing: 8.w,
                                runSpacing: 6.h,
                                children: [
                                  if (linkedAlacak > 0)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(999.r),
                                      ),
                                      child: Text(
                                        'Alacak: ${currencyFormat.format(linkedAlacak.toInt())} ₺',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: Colors.green[700],
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  if (linkedBorc > 0)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(999.r),
                                      ),
                                      child: Text(
                                        'Borç: ${currencyFormat.format(linkedBorc.toInt())} ₺',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: Colors.red[700],
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, size: 18.sp, color: Colors.grey[700]),
            onSelected: (value) async {
              if (value == 'delete') {
                await _deleteNoteLine(item.noteLine!);
                return;
              }
              if (value == 'edit') {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPersonNotesPage(
                      personId: widget.personId,
                      editNoteLine: item.noteLine!,
                      initialText: entry.text,
                    ),
                  ),
                );
                if (result == true) {
                  _hasChanges = true;
                  _loadPerson();
                }
                return;
              }
              if (value == 'alacak' || value == 'borc') {
                final type =
                    value == 'alacak' ? DebtType.alacak : DebtType.borc;
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditTransactionPage(
                      personId: widget.personId,
                      initialType: type,
                      initialNote: entry.text,
                      initialSourceNoteLine: item.noteLine!,
                    ),
                  ),
                );
                if (result == true) {
                  _hasChanges = true;
                  _loadPerson();
                }
                return;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'alacak', child: Text('Alacak ekle')),
              PopupMenuItem(value: 'borc', child: Text('Borç ekle')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'edit', child: Text('Düzenle')),
              PopupMenuItem(value: 'delete', child: Text('Notu sil')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesOnlySection() {
    final raw = _person?.note?.trim();
    final hasNotes = raw != null && raw.isNotEmpty;
    if (!hasNotes) {
      return Padding(
        padding: EdgeInsets.only(top: 10.h),
        child: Text(
          'Henüz not yok. İlk notu ekleyin.',
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
        ),
      );
    }

    // Notları satır satır parse edip en yeni en üstte göster
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final noteItems = <({int idx, _LedgerItem item})>[];
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      DateTime? dt;
      _QuickNoteTone tone = _QuickNoteTone.normal;
      String text = line;
      final dashIdx = line.indexOf(' - ');
      if (dashIdx > 0) {
        final maybeDate = line.substring(0, dashIdx).trim();
        final rest = line.substring(dashIdx + 3).trim();
        try {
          dt = DateFormat('dd.MM.yyyy', 'tr_TR').parseStrict(maybeDate);
          tone = _toneFromPayload(rest);
          text = _stripToneMarker(rest).replaceAll(_brToken, '\n');
        } catch (_) {}
      }
      noteItems.add((
        idx: i,
        item: _LedgerItem.note(
          sortDate: dt ?? DateTime.fromMillisecondsSinceEpoch(0),
          noteLine: line,
          entry: _LedgerNoteEntry(date: dt, text: text, tone: tone),
        ),
      ));
    }
    // En yeni en üstte:
    // - Önce tarihe göre (desc)
    // - Aynı tarihte: son eklenen satır (yüksek index) en üstte
    noteItems.sort((a, b) {
      final dateCmp = b.item.sortDate.compareTo(a.item.sortDate);
      if (dateCmp != 0) return dateCmp;
      return b.idx.compareTo(a.idx);
    });

    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Column(
        children: noteItems.map((e) => _buildNoteLedgerRow(e.item)).toList(),
      ),
    );
  }

  Widget _buildUnifiedLedgerSection(List<DebtTransaction> transactions) {
    final items = _buildUnifiedLedgerItems(transactions);
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
        ),
        child: Text(
          'Henüz kayıt yok. Not ekleyebilir veya işlem oluşturabilirsiniz.',
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
        ),
      );
    }

    final txItems =
        items.where((it) => it.type == _LedgerItemType.transaction).toList();

    if (txItems.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
        ),
        child: Text(
          'Henüz işlem yok. İstersen alacak/borç işlemi ekleyebilirsin.',
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
        ),
      );
    }

    return Column(
      children: txItems.map((it) {
        final t = it.transaction!;
        return Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: _TransactionCard(
            transaction: t,
            paidAmount: _getPaidAmount(t.id),
            payments: _getPaymentsForTransaction(t.id),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditTransactionPage(
                    personId: widget.personId,
                    transaction: t,
                  ),
                ),
              );
              if (result == true) {
                _hasChanges = true;
                _loadPerson();
              }
            },
            onAddPayment: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddPaymentPage(
                    transaction: t,
                  ),
                ),
              );
              if (result == true) {
                _hasChanges = true;
                _loadPerson();
              }
            },
            onDelete: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('İşlemi Sil'),
                  content: const Text(
                      'Bu işlemi silmek istediğinize emin misiniz? Tüm ödemeler de silinecektir.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('İptal'),
                    ),
                    TextButton(
                      onPressed: () {
                        final paymentsBox =
                            HiveService.getBox<Payment>('payments');
                        final payments = paymentsBox.values
                            .where((p) => p.transactionId == t.id)
                            .toList();
                        for (final payment in payments) {
                          paymentsBox.delete(payment.id);
                        }
                        Navigator.pop(context);
                        _deleteTransaction(t.id);
                      },
                      child: const Text('Sil',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  List<DebtTransaction> _getTransactions() {
    final transactionsBox =
        HiveService.getBox<DebtTransaction>('debt_transactions');
    final transactions = transactionsBox.values
        .where((t) => t.personId == widget.personId)
        .toList();
    transactions.sort((a, b) => b.date.compareTo(a.date)); // En yeni önce
    return transactions;
  }

  Map<String, double> _getBalances() {
    final transactions = _getTransactions();
    final paymentsBox = HiveService.getBox<Payment>('payments');

    double totalAlacak = 0;
    double totalBorc = 0;
    double paidAlacak = 0;
    double paidBorc = 0;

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

  List<Payment> _getPaymentsForTransaction(String transactionId) {
    final paymentsBox = HiveService.getBox<Payment>('payments');
    final payments = paymentsBox.values
        .where((p) => p.transactionId == transactionId)
        .toList();
    payments.sort((a, b) => b.date.compareTo(a.date));
    return payments;
  }

  double _getPaidAmount(String transactionId) {
    final payments = _getPaymentsForTransaction(transactionId);
    return payments.fold(0.0, (sum, p) => sum + p.amount);
  }

  void _deleteTransaction(String transactionId) {
    final transactionsBox =
        HiveService.getBox<DebtTransaction>('debt_transactions');
    transactionsBox.delete(transactionId);
    _hasChanges = true;
    _loadPerson();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('İşlem silindi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_person == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Kişi Detayı'),
        ),
        body: const Center(child: Text('Kişi bulunamadı')),
      );
    }

    final transactions = _getTransactions();
    final balances = _getBalances();
    final netBalance = balances['netBalance'] ?? 0;
    final remainingAlacak = balances['remainingAlacak'] ?? 0;
    final remainingBorc = balances['remainingBorc'] ?? 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _hasChanges);
      },
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _person!.name,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditPersonPage(person: _person),
                ),
              );
              if (result == true) {
                _loadPerson();
              }
            },
            tooltip: 'Düzenle',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: Colors.red,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Kişiyi Sil'),
                  content: const Text(
                      'Bu kişiyi silmek istediğinize emin misiniz? Tüm işlemleri de silinecektir.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('İptal'),
                    ),
                    TextButton(
                      onPressed: () {
                        // Kişiyi ve tüm işlemlerini sil
                        final personsBox =
                            HiveService.getBox<Person>('persons');
                        final transactionsBox =
                            HiveService.getBox<DebtTransaction>(
                                'debt_transactions');
                        final paymentsBox =
                            HiveService.getBox<Payment>('payments');

                        // Ödemeleri sil
                        final transactions = transactionsBox.values
                            .where((t) => t.personId == _person!.id)
                            .toList();
                        for (final transaction in transactions) {
                          final payments = paymentsBox.values
                              .where((p) => p.transactionId == transaction.id)
                              .toList();
                          for (final payment in payments) {
                            paymentsBox.delete(payment.id);
                          }
                          transactionsBox.delete(transaction.id);
                        }

                        // Kişiyi sil
                        personsBox.delete(_person!.id);

                        Navigator.pop(context);
                        Navigator.pop(context, true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Kişi silindi')),
                        );
                      },
                      child: const Text('Sil',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            tooltip: 'Sil',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadPerson();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kişi Bilgileri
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
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kişi Bilgileri',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  _person!.name,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      if (_person!.phone != null)
                        _buildPhoneRow(_person!.phone!),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              _buildNetSummaryCard(
                remainingAlacak: remainingAlacak,
                remainingBorc: remainingBorc,
                netBalance: netBalance,
              ),
              SizedBox(height: 16.h),

              Text(
                'Notlar',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 10.h),
              _buildQuickNoteComposer(),
              _buildNotesOnlySection(),
              SizedBox(height: 12.h),

              Row(
                children: [
                  Text(
                    'Alacak-Verecek',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add_circle),
                    color: AppColors.green,
                    tooltip: 'İşlem ekle',
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddEditTransactionPage(
                            personId: widget.personId,
                          ),
                        ),
                      );
                      if (result == true) {
                        _hasChanges = true;
                        _loadPerson();
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              _buildUnifiedLedgerSection(transactions),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildPhoneRow(String phone) {
    final cleaned = phone.trim();
    final canCall = cleaned.isNotEmpty;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: canCall ? _callPerson : null,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: canCall
                    ? Colors.blue.withValues(alpha: 0.10)
                    : Colors.grey.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.phone,
                color: canCall ? Colors.blue : Colors.grey[500],
                size: 20.sp,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Telefon',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  cleaned,
                  style: TextStyle(
                    fontSize: 16.sp,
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
}

class _TransactionCard extends StatelessWidget {
  final DebtTransaction transaction;
  final double paidAmount;
  final List<Payment> payments;
  final VoidCallback onTap;
  final VoidCallback onAddPayment;
  final VoidCallback onDelete;

  const _TransactionCard({
    required this.transaction,
    required this.paidAmount,
    required this.payments,
    required this.onTap,
    required this.onAddPayment,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0', 'en_US');
    final dateFormat = DateFormat('dd MMM yyyy', 'tr_TR');
    final isAlacak = transaction.type == DebtType.alacak;
    final color = isAlacak ? Colors.green : Colors.red;
    final remainingAmount = transaction.amount - paidAmount;
    final isFullyPaid = remainingAmount <= 0;
    final cleanedNote = transaction.note
        ?.replaceFirst(RegExp(r'^\[\[NREF:[A-Za-z0-9_\-=\+\/]+\]\]'), '')
        .trim();

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isFullyPaid
              ? Colors.green.withValues(alpha: 0.04)
              : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isFullyPaid
                ? Colors.green.withValues(alpha: 0.35)
                : color.withValues(alpha: 0.22),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              Container(
                width: 4.w,
                height: 56.h,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Padding(
                    padding: EdgeInsets.only(right: 6.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(
                      children: [
                        Icon(
                          isAlacak ? Icons.call_received : Icons.call_made,
                          size: 18.sp,
                          color: color,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          transaction.type.displayName,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                          child: Text(
                            isAlacak ? 'Alacak' : 'Borç',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          dateFormat.format(transaction.date),
                          style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    if (isFullyPaid) ...[
                      SizedBox(height: 8.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(9.r),
                          border: Border.all(
                            color: Colors.green.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 16.sp,
                              color: Colors.green[700],
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Ödeme tamamlandı',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.green[700],
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (cleanedNote != null && cleanedNote.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Text(
                          cleanedNote,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: color.withValues(alpha: 0.16)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _summaryCell(
                              title: isAlacak ? 'Alacak' : 'Borç',
                              value:
                                  '${currencyFormat.format(transaction.amount.toInt())} ₺',
                              color: color,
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
                              value: '${currencyFormat.format(paidAmount.toInt())} ₺',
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
                              title: isFullyPaid ? 'Ödeme' : 'Kalan',
                              value: isFullyPaid
                                  ? 'Tamamlandı'
                                  : '${currencyFormat.format(remainingAmount.toInt())} ₺',
                              color: isFullyPaid
                                  ? Colors.green
                                  : (Colors.orange[800] ?? Colors.orange),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (payments.isNotEmpty) ...[
                      SizedBox(height: 10.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: Colors.blue.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 16.sp,
                                  color: Colors.blue[700],
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Ödeme Geçmişi',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            ...payments.map((p) {
                              final paidAt = dateFormat.format(p.date);
                              final paidAmount =
                                  '${currencyFormat.format(p.amount.toInt())} ₺';
                              final note = p.note?.trim();

                              return Padding(
                                padding: EdgeInsets.only(bottom: 6.h),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 7.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: Colors.blue.withValues(alpha: 0.10),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              paidAt,
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                color: Colors.grey[700],
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            paidAmount,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.blue[700],
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (note != null && note.isNotEmpty) ...[
                                        SizedBox(height: 3.h),
                                        Text(
                                          note,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.black87,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                    if (!isFullyPaid) ...[
                      SizedBox(height: 10.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: onAddPayment,
                          icon: Icon(Icons.payment, size: 18.sp),
                          label: Text(
                            'Ödeme Ekle',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                color: Colors.red[400],
                // Silme onayı parent'ta tek dialog ile yönetiliyor.
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }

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
}
