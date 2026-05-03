String convertArabicToEnglishNumbers(String input) {
  const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

  String result = input;
  for (int i = 0; i < 10; i++) {
    result = result.replaceAll(arabicDigits[i], englishDigits[i]);
  }
  return result;
}
