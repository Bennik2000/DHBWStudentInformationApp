import 'package:flutter/material.dart';

TextStyle? textStyleDailyScheduleEntryWidgetProfessor(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall;

TextStyle? textStyleDailyScheduleEntryWidgetTitle(BuildContext context) =>
    Theme.of(context)
        .textTheme
        .headlineMedium
        ?.copyWith(color: Theme.of(context).textTheme.titleLarge?.color);

TextStyle? textStyleDailyScheduleEntryWidgetType(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w300,
          letterSpacing: 0.15,
        );

TextStyle? textStyleDailyScheduleEntryWidgetTimeStart(BuildContext context) =>
    Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        );

TextStyle? textStyleDailyScheduleEntryWidgetTimeEnd(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall;

TextStyle? textStyleDailyScheduleCurrentDate(BuildContext context) =>
    Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: Theme.of(context).textTheme.headlineSmall?.color,
        );
TextStyle? textStyleDailyScheduleNoEntries(BuildContext context) =>
    Theme.of(context).textTheme.headlineSmall;

TextStyle? textStyleScheduleEntryWidgetTitle(BuildContext context) =>
    Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.normal,
        );

TextStyle? textStyleScheduleEntryBottomPageTitle(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall;

TextStyle? textStyleScheduleEntryBottomPageTimeFromTo(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall;

TextStyle? textStyleScheduleEntryBottomPageTime(BuildContext context) =>
    Theme.of(context).textTheme.headlineSmall;

TextStyle? textStyleScheduleEntryBottomPageType(BuildContext context) =>
    Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w300,
        );

TextStyle? textStyleScheduleWidgetColumnTitleDay(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w300,
        );
