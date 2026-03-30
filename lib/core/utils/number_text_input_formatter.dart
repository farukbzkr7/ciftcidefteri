import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class NumberTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final NumberFormat formatter = NumberFormat.decimalPattern('tr_TR');
    formatter.maximumFractionDigits = 0; // Tam sayı

    String newText = newValue.text.replaceAll('.', ''); // Mevcut noktaları kaldır

    // Eğer yeni değer sadece rakamlardan oluşuyorsa formatla
    if (int.tryParse(newText) != null) {
      final int selectionIndex = newValue.selection.end;
      final String formattedText = formatter.format(int.parse(newText));

      // İmleç pozisyonunu ayarla
      int numDots = formattedText.split('.').length - 1;
      int oldNumDots = oldValue.text.split('.').length - 1;
      int delta = numDots - oldNumDots;

      return newValue.copyWith(
        text: formattedText,
        selection: TextSelection.collapsed(
          // iOS/Flutter bazı durumlarda selection range'i güncellendikten sonra
          // metin uzunluğundan büyük kalabiliyor. Bunu engellemek için clamp ediyoruz.
          offset: (selectionIndex + delta).clamp(0, formattedText.length),
        ),
      );
    }

    return oldValue; // Geçersiz giriş ise eski değeri koru
  }
}


