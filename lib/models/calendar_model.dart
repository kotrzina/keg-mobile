/// Data model for calendar events parsed from iCal format.
class CalendarEvent {
  final String uid;
  final String summary;
  final DateTime start;
  final DateTime? end;

  const CalendarEvent({
    required this.uid,
    required this.summary,
    required this.start,
    this.end,
  });

  /// Parse a VEVENT block from iCal format.
  /// Handles: DTSTART, DTEND, SUMMARY, UID
  /// Date formats: YYYYMMDDTHHMMSSZ (datetime) and YYYYMMDD (all-day)
  factory CalendarEvent.fromIcal(String veventBlock) {
    String? uid;
    String? summary;
    DateTime? start;
    DateTime? end;

    final lines = veventBlock.split(RegExp(r'\r?\n'));

    for (var i = 0; i < lines.length; i++) {
      var line = lines[i];

      // Handle line folding (continuation lines start with space or tab)
      while (i + 1 < lines.length &&
          (lines[i + 1].startsWith(' ') || lines[i + 1].startsWith('\t'))) {
        i++;
        line += lines[i].substring(1);
      }

      if (line.startsWith('UID:')) {
        uid = line.substring(4).trim();
      } else if (line.startsWith('SUMMARY:')) {
        summary = _unescapeIcalText(line.substring(8).trim());
      } else if (line.startsWith('DTSTART')) {
        start = _parseIcalDate(line);
      } else if (line.startsWith('DTEND')) {
        end = _parseIcalDate(line);
      }
    }

    if (uid == null || summary == null || start == null) {
      throw FormatException('Invalid VEVENT: missing required fields');
    }

    return CalendarEvent(
      uid: uid,
      summary: summary,
      start: start,
      end: end,
    );
  }

  /// Parse iCal date/datetime value.
  /// Supports: YYYYMMDDTHHMMSSZ, YYYYMMDDTHHMMSS, YYYYMMDD
  static DateTime? _parseIcalDate(String line) {
    // Extract value after colon (handles properties like DTSTART;VALUE=DATE:20250215)
    final colonIndex = line.indexOf(':');
    if (colonIndex == -1) return null;

    final value = line.substring(colonIndex + 1).trim();
    if (value.isEmpty) return null;

    try {
      if (value.length == 8) {
        // All-day event: YYYYMMDD
        return DateTime(
          int.parse(value.substring(0, 4)),
          int.parse(value.substring(4, 6)),
          int.parse(value.substring(6, 8)),
        );
      } else if (value.length >= 15) {
        // Datetime: YYYYMMDDTHHMMSS or YYYYMMDDTHHMMSSZ
        final year = int.parse(value.substring(0, 4));
        final month = int.parse(value.substring(4, 6));
        final day = int.parse(value.substring(6, 8));
        final hour = int.parse(value.substring(9, 11));
        final minute = int.parse(value.substring(11, 13));
        final second = int.parse(value.substring(13, 15));

        if (value.endsWith('Z')) {
          // UTC time
          return DateTime.utc(year, month, day, hour, minute, second).toLocal();
        } else {
          // Local time (or check for TZID in the property)
          return DateTime(year, month, day, hour, minute, second);
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Unescape iCal text (handles \, \; \n sequences)
  static String _unescapeIcalText(String text) {
    return text
        .replaceAll(r'\,', ',')
        .replaceAll(r'\;', ';')
        .replaceAll(r'\n', '\n')
        .replaceAll(r'\\', r'\');
  }

  /// Check if event starts within the next N days.
  bool isWithinDays(int days) {
    final now = DateTime.now();
    final cutoff = now.add(Duration(days: days));
    return start.isAfter(now.subtract(const Duration(days: 1))) &&
        start.isBefore(cutoff);
  }

  /// Check if event is in the future (not past).
  bool get isUpcoming {
    final now = DateTime.now();
    // For all-day events, consider them upcoming until the end of the day
    final eventEnd = end ?? start.add(const Duration(days: 1));
    return eventEnd.isAfter(now);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalendarEvent &&
          runtimeType == other.runtimeType &&
          uid == other.uid;

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() => 'CalendarEvent(uid: $uid, summary: $summary, start: $start)';
}
