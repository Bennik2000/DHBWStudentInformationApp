import 'package:dhbwstudentapp/schedule/model/schedule_entry.dart';

class ScheduleEntryAlignmentInformation {
  final ScheduleEntry entry;

  double leftColumn = 0;
  double rightColumn = 1;

  ScheduleEntryAlignmentInformation(this.entry);
}

///
/// Event layout algorithm from here:
/// https://stackoverflow.com/questions/11311410/visualization-of-calendar-events-algorithm-to-layout-events-with-maximum-width
///
class ScheduleEntryAlignmentAlgorithm {
  List<ScheduleEntryAlignmentInformation> layoutEntries(
    List<ScheduleEntry> entries,
  ) {
    var events = entries
        .map(
          (e) => ScheduleEntryAlignmentInformation(e),
        )
        .toList();

    events.sort((e1, e2) {
      final start1 = e1.entry.start;
      final start2 = e2.entry.start;
      if (start1 == null && start2 == null) return 0;
      if (start1 == null) return 1;
      if (start2 == null) return -1;
      var result = start1.compareTo(start2);

      if (result == 0) {
        final end1 = e1.entry.end;
        final end2 = e2.entry.end;
        if (end1 == null && end2 == null) return 0;
        if (end1 == null) return 1;
        if (end2 == null) return -1;
        result = end2.compareTo(end1);
      }
      return result;
    });

    List<List<ScheduleEntryAlignmentInformation>> columns = [[]];

    DateTime? lastEventEnd;

    for (var event in events) {
      final eventStart = event.entry.start;
      if (eventStart == null) continue;

      if (!eventStart
          .isBefore(lastEventEnd ?? DateTime.fromMillisecondsSinceEpoch(0))) {
        _packEvents(columns);
        columns.clear();
        lastEventEnd = null;
      }

      bool placed = false;

      // Try to put the event in one existing column.
      for (var column in columns) {
        if (column.isEmpty || !_entriesCollide(column.last.entry, event.entry)) {
          column.add(event);
          placed = true;
          break;
        }
      }

      // If the event could not be fit into one existing column, add a new one
      if (!placed) {
        columns.add([event]);
      }

      final eventEnd = event.entry.end;
      if (eventEnd != null && (lastEventEnd == null || eventEnd.isAfter(lastEventEnd))) {
        lastEventEnd = eventEnd;
      }
    }

    _packEvents(columns);

    return events;
  }

  bool _entriesCollide(ScheduleEntry entry1, ScheduleEntry entry2) {
    final start1 = entry1.start;
    final end1 = entry1.end;
    final start2 = entry2.start;
    final end2 = entry2.end;
    if (start1 == null || end1 == null || start2 == null || end2 == null) {
      return false;
    }
    return start1.isBefore(end2) && start2.isBefore(end1);
  }

  void _packEvents(List<List<ScheduleEntryAlignmentInformation>> columns) {
    int columnIndex = 0;
    for (var column in columns) {
      for (var event in column) {
        var span = _expandEvent(event, columnIndex, columns);
        event.leftColumn = columnIndex / columns.length;
        event.rightColumn = (columnIndex + span) / columns.length;
      }
      columnIndex++;
    }
  }

  int _expandEvent(
    ScheduleEntryAlignmentInformation event,
    int columnIndex,
    List<List<ScheduleEntryAlignmentInformation>> columns,
  ) {
    var span = 1;
    for (var column in columns.skip(columnIndex + 1)) {
      for (var ev in column) {
        if (_entriesCollide(ev.entry, event.entry)) {
          return span;
        }
      }
      span++;
    }
    return span;
  }
}
