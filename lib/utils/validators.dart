// lib/utils/validators.dart
//
// Centralised form validation for MediTrack.
// Every TextFormField validator in the auth screens routes through here
// so the rules stay consistent.

class Validators {
  Validators._();

  // -------------------------------------------------------------------------
  // Name (first name / last name)
  // - required
  // - 2–40 chars
  // - letters, spaces, hyphens and apostrophes only (e.g. "O'Brien", "Mary-Jane")
  // -------------------------------------------------------------------------
  static String? name(String? value, {String field = 'Name'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field is required';
    if (v.length < 2) return '$field must be at least 2 characters';
    if (v.length > 40) return '$field is too long';
    if (!RegExp(r"^[A-Za-z][A-Za-z\s'-]*$").hasMatch(v)) {
      return '$field must contain only letters';
    }
    return null;
  }

  // -------------------------------------------------------------------------
  // Ghanaian phone number
  // Accepts user input with spaces or dashes, then strips them.
  // Final form must be +233 followed by 9 digits, starting with 2–5 or 7 (GH mobile prefixes).
  // e.g. +233 24 123 4567  ->  +233241234567
  // -------------------------------------------------------------------------
  static String? ghanaPhone(String? value, {String field = 'Phone number'}) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return '$field is required';

    final cleaned = raw.replaceAll(RegExp(r'[\s-]'), '');

    if (!cleaned.startsWith('+233')) {
      return '$field must start with +233';
    }
    // +233 followed by exactly 9 digits, first digit 2–5 or 7 (GH mobile range)
    if (!RegExp(r'^\+233[2-57][0-9]{8}$').hasMatch(cleaned)) {
      return 'Enter a valid Ghana number, e.g. +233 24 123 4567';
    }
    return null;
  }

  /// Returns a phone value normalised to `+233XXXXXXXXX` (no spaces/dashes).
  /// Call this **after** validation has passed.
  static String normalisePhone(String value) =>
      value.trim().replaceAll(RegExp(r'[\s-]'), '');

  // -------------------------------------------------------------------------
  // Email — basic shape + must be from a recognised provider
  // -------------------------------------------------------------------------
  static const List<String> allowedEmailDomains = [
    'gmail.com',
    'outlook.com',
    'hotmail.com',
    'yahoo.com',
    'icloud.com',
    'live.com',
    'mail.com',
    'protonmail.com',
    'proton.me',
  ];

  static String? email(String? value) {
    final v = value?.trim().toLowerCase() ?? '';
    if (v.isEmpty) return 'Email is required';

    final shape = RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');
    if (!shape.hasMatch(v)) return 'Enter a valid email address';

    final domain = v.split('@').last;
    if (!allowedEmailDomains.contains(domain)) {
      return 'Use Gmail, Outlook, Yahoo, iCloud, etc.';
    }
    return null;
  }

  // -------------------------------------------------------------------------
  // Password
  // Min 8 chars, at least 1 uppercase, 1 lowercase, 1 digit.
  // -------------------------------------------------------------------------
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (v.length > 72) return 'Password is too long';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add at least one uppercase letter';
    if (!RegExp(r'[a-z]').hasMatch(v)) return 'Add at least one lowercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add at least one number';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  // -------------------------------------------------------------------------
  // Date of birth (DD/MM/YYYY) — must be a real date, age between 13 and 120.
  // -------------------------------------------------------------------------
  static String? dateOfBirth(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Date of birth is required';

    final parts = v.split('/');
    if (parts.length != 3) return 'Use format DD/MM/YYYY';

    final day   = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year  = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) {
      return 'Invalid date';
    }

    DateTime dob;
    try {
      dob = DateTime(year, month, day);
      // Catches things like 31/02/2000 — Dart rolls over silently, so check equality.
      if (dob.day != day || dob.month != month || dob.year != year) {
        return 'Invalid date';
      }
    } catch (_) {
      return 'Invalid date';
    }

    final now = DateTime.now();
    if (dob.isAfter(now)) return 'Date of birth cannot be in the future';

    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    if (age < 13)  return 'You must be at least 13 years old';
    if (age > 120) return 'Please enter a realistic date of birth';

    return null;
  }

  // -------------------------------------------------------------------------
  // Login password — relaxed: only check "not empty". Full rules run on register.
  // -------------------------------------------------------------------------
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }
}
