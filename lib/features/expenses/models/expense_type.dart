enum ExpenseType {
  mazot,
  gubre,
  ilac,
  tohum,
  diger,
}

extension ExpenseTypeExtension on ExpenseType {
  String get displayName {
    switch (this) {
      case ExpenseType.mazot:
        return 'Mazot';
      case ExpenseType.gubre:
        return 'Gübre';
      case ExpenseType.ilac:
        return 'İlaç';
      case ExpenseType.tohum:
        return 'Tohum';
      case ExpenseType.diger:
        return 'Diğer';
    }
  }
}

