import 'package:dhbwstudentapp/schedule/model/schedule.dart';
import 'package:dhbwstudentapp/schedule/model/schedule_entry.dart';
import 'package:dhbwstudentapp/schedule/model/schedule_query_result.dart';

///
/// Parses an ICAL file extracts all schedule entries
///
class IcalParser {
  /// Matches a calendar entry. The first group contains the text between
  /// the BEGIN:VEVENT and END:VEVENT
  final String calendarEntryRegex = "BEGIN:VEVENT(.*?)END:VEVENT";

  /// Matches a property in the form of:
  /// KEY:Value
  /// or:
  /// DTSTAMP;VALUE=DATE-TIME:20201008T000006Z
  final String propertyRegex = r"([^;:\n\r\s]+)(;[^:]*)?:(.*)";

  /// Matches the date time format:
  /// YYYYMMDDTHHmmss
  final String dateTimeRegex =
      "([0-9]{4})([0-9]{2})([0-9]{2})T([0-9]{2})([0-9]{2})([0-9]{2})(Z?)";

  ScheduleQueryResult parseIcal(String icalData) {
    var regex = RegExp(
      calendarEntryRegex,
      multiLine: true,
      unicode: true,
      dotAll: true,
    );

    var matches = regex.allMatches(icalData);

    List<ScheduleEntry> entries = [];

    for (var match in matches) {
      var entry = _parseEntry(match.group(1) ?? "");
      entries.add(entry);
    }

    return ScheduleQueryResult(
      Schedule.fromList(entries),
      [],
    );
  }

  ScheduleEntry _parseEntry(String entryData) {
    var allProperties = RegExp(
      propertyRegex,
      unicode: true,
    ).allMatches(entryData);

    Map<String, String> properties = {};

    for (var property in allProperties) {
      final key = property.group(1);
      final value = property.group(3);
      if (key != null && value != null) {
        properties[key] = value;
      }
    }

    return ScheduleEntry(
      start: _parseDate(properties["DTSTART"]),
      end: _parseDate(properties["DTEND"]),
      room: properties["LOCATION"],
      title: properties["SUMMARY"],
      type: ScheduleEntryType.Class,
      details: properties["DESCRIPTION"] ?? "",
      professor: "",
    );
  }

  DateTime? _parseDate(String? date) {
    var match = RegExp(
      dateTimeRegex,
      unicode: true,
    ).firstMatch(date ?? "");

    if (match == null) {
      return null;
    }

    return DateTime(
      int.tryParse(match.group(1) ?? '') ?? 0,
      int.tryParse(match.group(2) ?? '') ?? 1,
      int.tryParse(match.group(3) ?? '') ?? 1,
      int.tryParse(match.group(4) ?? '') ?? 0,
      int.tryParse(match.group(5) ?? '') ?? 0,
      int.tryParse(match.group(6) ?? '') ?? 0,
    );
  }
}
