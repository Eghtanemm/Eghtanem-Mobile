String convertToArabicNumeral(int number) {
  const arabicNumerals = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number.toString().split('').map((digit) {
    if (digit == '-') return '-';
    return arabicNumerals[int.parse(digit)];
  }).join();
}
