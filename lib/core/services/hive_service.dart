import 'package:cifci_rehberi/features/fields/models/field.dart';
import 'package:cifci_rehberi/features/fields/models/irrigation.dart';
import 'package:cifci_rehberi/features/fields/models/field_note.dart';
import 'package:cifci_rehberi/features/expenses/models/expense.dart';
import 'package:cifci_rehberi/features/expenses/models/expense_type_adapter.dart';
import 'package:cifci_rehberi/features/debts/models/debt.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type_adapter.dart';
import 'package:cifci_rehberi/features/debts/models/person.dart';
import 'package:cifci_rehberi/features/debts/models/debt_transaction.dart';
import 'package:cifci_rehberi/features/debts/models/payment.dart';
import 'package:cifci_rehberi/features/notes/models/note.dart';
import 'package:flutter/foundation.dart';

import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static Future<void> initializeHive() async {
    try {
      await Hive.initFlutter();

      // Custom Adapter Kayıtları
      if (!Hive.isAdapterRegistered(101)) {
        Hive.registerAdapter(ExpenseTypeAdapter());
      }
      if (!Hive.isAdapterRegistered(102)) {
        Hive.registerAdapter(DebtTypeAdapter());
      }

      // Model Adapter Kayıtları
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(FieldAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(ExpenseAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(DebtAdapter());
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(NoteAdapter());
      }
      if (!Hive.isAdapterRegistered(6)) {
        Hive.registerAdapter(IrrigationAdapter());
      }
      if (!Hive.isAdapterRegistered(7)) {
        Hive.registerAdapter(FieldNoteAdapter());
      }
      if (!Hive.isAdapterRegistered(8)) {
        Hive.registerAdapter(PersonAdapter());
      }
      if (!Hive.isAdapterRegistered(9)) {
        Hive.registerAdapter(DebtTransactionAdapter());
      }
      if (!Hive.isAdapterRegistered(10)) {
        Hive.registerAdapter(PaymentAdapter());
      }

      // Box'ları aç
      await _openBoxIfNotOpen<Field>('fields');
      await _openBoxIfNotOpen<Expense>('expenses');
      await _openBoxIfNotOpen<Debt>('debts');
      await _openBoxIfNotOpen<Note>('notes');
      await _openBoxIfNotOpen<Irrigation>('irrigations');
      await _openBoxIfNotOpen<FieldNote>('field_notes');
      await _openBoxIfNotOpen<Person>('persons');
      await _openBoxIfNotOpen<DebtTransaction>('debt_transactions');
      await _openBoxIfNotOpen<Payment>('payments');

      // İlk açılış flag'i için basit bir box
      if (!Hive.isBoxOpen('app_settings')) {
        await Hive.openBox('app_settings');
      }

      // ProStatus box (subscription) - Pro durumunu kalıcı tutmak için

      debugPrint("Hive başlatıldı ve kutular açıldı.");
    } catch (e) {
      debugPrint("Hive başlatma hatası: $e");
      rethrow;
    }
  }

  static Future<void> _openBoxIfNotOpen<T>(String boxName) async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<T>(boxName);
    }
  }

  static Box<T> getBox<T>(String boxName) => Hive.box<T>(boxName);

  static Box getAppSettingsBox() => Hive.box('app_settings');
}
