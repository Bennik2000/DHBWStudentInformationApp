import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

const _widgetChannel = MethodChannel('de.bennik2000.dhbwstudentapp/widget');

Future<String> getDatabasePath(String databaseName) async {
  Directory documentsDirectory = await getApplicationDocumentsDirectory();

  var path = join(documentsDirectory.path, databaseName);

  if (Platform.isIOS) {
    path = await _getiOSDatabasePathAndMigrate(path, databaseName);
  }

  return path;
}

Future<String> _getiOSDatabasePathAndMigrate(
  String oldPath,
  String databaseName,
) async {
  // Since the iOS widget needs access to the schedule database,
  // it must be saved in a group shared between the app module and the widget
  // module. "Migration" means that the database at the old path gets
  // copied to the new path

  String groupDirectoryPath;
  try {
    groupDirectoryPath = await _widgetChannel.invokeMethod(
      'getAppGroupDirectory',
      'group.de.bennik2000.dhbwstudentapp',
    );
  } on PlatformException catch (_) {
    return oldPath;
  }

  var newPath = join(groupDirectoryPath, databaseName);

  var migrateSuccess = await _migrateOldDatabase(oldPath, newPath);

  if (!migrateSuccess) {
    // ignore: avoid_print
    print("Failed to migrate database");
  }

  return newPath;
}

Future<bool> _migrateOldDatabase(String oldPath, String newPath) async {
  try {
    var newFile = File(newPath);
    var oldFile = File(oldPath);

    if (await oldFile.exists() && !(await newFile.exists())) {
      print("Migrating database...");
      await oldFile.copy(newPath);
      await oldFile.delete();
    }
  } on Exception {
    return false;
  }

  return true;
}
