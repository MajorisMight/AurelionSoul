// lib/shared/utils/date_helpers.dart

/// Checks if the day has changed since the last recorded date string.
bool hasDayChanged(String? dateString) {
  // If there's no stored date, it's definitely the first check-in.
  if (dateString == null) return true;

  try {
    final lastCheckInDate = DateTime.parse(dateString);
    final now = DateTime.now();

    // Compare year, month, and day. If any are different, it's a new day.
    return now.year != lastCheckInDate.year ||
        now.month != lastCheckInDate.month ||
        now.day != lastCheckInDate.day;
  } catch (e) {
    // If parsing fails for any reason, default to showing the check-in.
    return true;
  }
}