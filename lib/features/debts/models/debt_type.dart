enum DebtType {
  borc,
  alacak,
}

extension DebtTypeExtension on DebtType {
  String get displayName {
    switch (this) {
      case DebtType.borc:
        return 'Borç';
      case DebtType.alacak:
        return 'Alacak';
    }
  }
}

