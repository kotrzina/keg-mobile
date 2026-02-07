import 'package:http/http.dart' as http;
import '../models/calendar_model.dart';

/// Service for fetching and parsing iCal calendar data.
class CalendarService {
  static const List<String> _calendarUrls = [
    'https://calendar.google.com/calendar/ical/f0cf1f1a540c9185bd49a4af9a722105caed9e3ad9186349eaff7f77888096cc%40group.calendar.google.com/private-ab5312e2da1d4bf716b97be69d237ad0/basic.ics',
    'https://calendar.google.com/calendar/ical/4eb359e4d00ffa89a420c48e0599508464eacb67b4bdb8f7aaf52339a5ceca40%40group.calendar.google.com/public/basic.ics',
  ];

  /// Fetch events from all calendars in parallel.
  /// Returns merged, deduplicated, sorted list of upcoming events.
  Future<List<CalendarEvent>> fetchEvents() async {
    final responses = await Future.wait(
      _calendarUrls.map((url) => http.get(Uri.parse(url))),
    );

    final allEvents = <CalendarEvent>[];
    for (final response in responses) {
      if (response.statusCode == 200) {
        allEvents.addAll(_parseIcal(response.body));
      }
    }

    // Dedupe by UID, filter upcoming, sort by start date
    final seen = <String>{};
    return allEvents
        .where((e) => e.isUpcoming && seen.add(e.uid))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  /// Parse iCal data into CalendarEvent list.
  List<CalendarEvent> _parseIcal(String icalData) {
    final events = <CalendarEvent>[];

    // Find all VEVENT blocks
    final veventRegex = RegExp(
      r'BEGIN:VEVENT\r?\n(.*?)END:VEVENT',
      dotAll: true,
    );

    for (final match in veventRegex.allMatches(icalData)) {
      try {
        final veventBlock = match.group(1) ?? '';
        events.add(CalendarEvent.fromIcal(veventBlock));
      } catch (_) {
        // Skip malformed events
      }
    }

    return events;
  }
}

/// Exception thrown when calendar operations fail.
class CalendarException implements Exception {
  final String message;
  CalendarException(this.message);

  @override
  String toString() => 'CalendarException: $message';
}
