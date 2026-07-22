class Validators {
  Validators._();

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    if (value.trim().length < 3) {
      return 'Name must contain at least 3 characters';
    }

    return null;
  }

  static String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return 'Age is required';
    }

    final age = int.tryParse(value);

    if (age == null) {
      return 'Enter a valid age';
    }

    if (age < 5 || age > 100) {
      return 'Age must be between 5 and 100';
    }

    return null;
  }

  static String? validateRating(String? value) {
    if (value == null || value.isEmpty) {
      return 'Rating is required';
    }

    final rating = int.tryParse(value);

    if (rating == null) {
      return 'Enter a valid rating';
    }

    if (rating < 100 || rating > 3000) {
      return 'Rating must be between 100 and 3000';
    }

    return null;
  }

  static String? validateTournament(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tournament name is required';
    }

    return null;
  }

  static String? validateLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Location is required';
    }

    return null;
  }
}