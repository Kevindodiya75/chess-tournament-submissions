extension StringExtension on String {
  String get capitalize {
    if (isEmpty) return this;

    return this[0].toUpperCase() + substring(1);
  }
}

extension IntegerExtension on int {
  bool get isEvenNumber => this % 2 == 0;
}