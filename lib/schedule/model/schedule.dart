import 'package:dhbwstudentapp/schedule/model/schedule_entry.dart';

class Schedule {
  final List<ScheduleEntry> entries;
  final List<String> urls = [];

  Schedule() : entries = <ScheduleEntry>[];

  Schedule.fromList(this.entries);

  void addEntry(ScheduleEntry entry) {
    entries.add(entry);
  }

  void merge(Schedule schedule) {
    // TODO: Return new schedule instead of adding it to the list
    urls.addAll(schedule.urls);

    for (var newEntry in schedule.entries) {
      if (entries.any((element) => element.equalsWithIdIgnored(newEntry))) {
        continue;
      }

      entries.add(newEntry);
    }
  }

  Schedule trim(DateTime startDate, DateTime endDate) {
    var newList = <ScheduleEntry>[];

    for (var entry in entries) {
      if (entry.end != null && entry.start != null &&
          startDate.isBefore(entry.end!) && endDate.isAfter(entry.start!)) {
        newList.add(entry);
      }
    }

    var schedule = Schedule.fromList(newList);
    schedule.urls.addAll(urls);

    return schedule;
  }

  DateTime? getStartDate() {
    if (entries.isEmpty) return null;

    var date = entries.reduce((ScheduleEntry a, ScheduleEntry b) {
      if (a.start == null) return b;
      if (b.start == null) return a;
      return a.start!.isBefore(b.start!) ? a : b;
    }).start;

    return date;
  }

  DateTime? getEndDate() {
    if (entries.isEmpty) return null;

    var date = entries.reduce((ScheduleEntry a, ScheduleEntry b) {
      if (a.end == null) return b;
      if (b.end == null) return a;
      return a.end!.isAfter(b.end!) ? a : b;
    }).end;

    return date;
  }

  DateTime? getStartTime() {
    DateTime? earliestTime;

    for (var entry in entries) {
      if (entry.start == null) continue;
      var entryTime = DateTime(
        0,
        1,
        1,
        entry.start!.hour,
        entry.start!.minute,
        entry.start!.second,
        entry.start!.millisecond,
        entry.start!.microsecond,
      );

      if (earliestTime == null || entryTime.isBefore(earliestTime)) {
        earliestTime = entryTime;
      }
    }

    return earliestTime;
  }

  DateTime? getEndTime() {
    DateTime? latestTime;

    for (var entry in entries) {
      if (entry.end == null) continue;
      var entryTime = DateTime(
        0,
        1,
        1,
        entry.end!.hour,
        entry.end!.minute,
        entry.end!.second,
        entry.end!.millisecond,
        entry.end!.microsecond,
      );

      if (latestTime == null || entryTime.isAfter(latestTime)) {
        latestTime = entryTime;
      }
    }

    return latestTime;
  }

  Schedule copyWith({List<ScheduleEntry>? entries}) {
    var schedule = Schedule.fromList(entries ?? this.entries);

    schedule.urls.addAll(urls);

    return schedule;
  }
}
