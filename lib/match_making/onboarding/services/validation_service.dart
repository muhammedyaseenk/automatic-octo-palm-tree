class ValidationService {
  // ----------------------------------------------------------
  // 🔐 Sanitize input to prevent XSS and basic injection
  // ----------------------------------------------------------
  static String sanitizeInput(String input) {
    if (input.isEmpty) return input;

return input
    .replaceAll(RegExp("<[^>]*>"), "") // Remove HTML tags
    .replaceAll(RegExp("[<>\"'`]"), "") // Remove dangerous characters
    .replaceAll(RegExp("javascript:", caseSensitive: false), "") // Remove JS
    .replaceAll(RegExp("on\\w+\\s*=", caseSensitive: false), "") // Remove event handlers
    .trim();


  }

  // ----------------------------------------------------------
  // 📧 Validate email (safe for Flutter Web)
  // ----------------------------------------------------------
  static bool isValidEmail(String email) {
    if (email.isEmpty) return true; // Optional field

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    return emailRegex.hasMatch(email);
  }

  // ----------------------------------------------------------
  // 📱 Validate phone number (10–15 digits after cleanup)
  // ----------------------------------------------------------
  static bool isValidPhone(String phone) {
    if (phone.isEmpty) return false;

    // Remove spaces, dashes, parentheses
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    return RegExp(r'^\d{10,15}$').hasMatch(cleaned);
  }

  // ----------------------------------------------------------
  // 🎂 Validate age
  // ----------------------------------------------------------
  static bool isValidAge(int? age) {
    return age != null && age >= 18 && age <= 80;
  }

  // ----------------------------------------------------------
  // 🧍 Validate name
  // Only letters, spaces, hyphens, apostrophes
  // ----------------------------------------------------------
  static bool isValidName(String name) {
    if (name.isEmpty) return false;

    return RegExp(r"^[a-zA-Z\s\-']{2,50}$").hasMatch(name);
  }

  // ----------------------------------------------------------
  // 📝 Validate biography content
  // (50–1000 chars and no sensitive contact details)
  // ----------------------------------------------------------
  static bool isValidBiography(String bio) {
    if (bio.length < 50 || bio.length > 1000) return false;

    final bannedWords = [
      'contact',
      'phone',
      'email',
      'whatsapp',
      'telegram',
      'instagram',
      'facebook',
      'twitter',
      'snapchat',
    ];

    final lower = bio.toLowerCase();

    return !bannedWords.any((word) => lower.contains(word));
  }

  // ----------------------------------------------------------
  // 🛡 Detect malicious patterns
  // ----------------------------------------------------------
  static bool containsMaliciousContent(String input) {
    final patterns = [
      RegExp(r'<script', caseSensitive: false),
      RegExp(r'javascript:', caseSensitive: false),
      RegExp(r'on\w+\s*=', caseSensitive: false),
      RegExp(r'data:text/html', caseSensitive: false),
      RegExp(r'vbscript:', caseSensitive: false),
    ];

    return patterns.any((p) => p.hasMatch(input));
  }

  // ----------------------------------------------------------
  // 🖼 Validate image file (placeholder)
  // ----------------------------------------------------------
  static bool isValidImageFile(dynamic file) {
    return true; // Placeholder — real validation will check mime type, size, etc.
  }

  // ----------------------------------------------------------
  // ⏱ Simple rate-limiting (1 request per second)
  // ----------------------------------------------------------
  static bool checkRateLimit(String action) {
    final key = 'rate_limit_$action';
    final now = DateTime.now().millisecondsSinceEpoch;
    final last = _rateLimitCache[key] ?? 0;

    if (now - last < 1000) return false; // Too fast (spam)
    _rateLimitCache[key] = now;

    return true;
  }

  static final Map<String, int> _rateLimitCache = {};
}
