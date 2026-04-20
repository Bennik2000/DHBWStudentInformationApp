import 'package:dhbwstudentapp/common/application_constants.dart';
import 'package:dhbwstudentapp/common/background/task_callback.dart';
import 'package:dhbwstudentapp/common/background/work_scheduler_service.dart';
import 'package:dhbwstudentapp/common/data/preferences/app_theme_enum.dart';
import 'package:dhbwstudentapp/common/data/preferences/preferences_provider.dart';
import 'package:dhbwstudentapp/common/i18n/localizations.dart';
import 'package:dhbwstudentapp/common/ui/viewmodels/root_view_model.dart';
import 'package:dhbwstudentapp/common/ui/widgets/title_list_tile.dart';
import 'package:dhbwstudentapp/date_management/data/calendar_access.dart';
import 'package:dhbwstudentapp/date_management/model/date_entry.dart';
import 'package:dhbwstudentapp/date_management/ui/calendar_export_page.dart';
import 'package:dhbwstudentapp/schedule/background/calendar_synchronizer.dart';
import 'package:dhbwstudentapp/schedule/ui/notification/next_day_information_notification.dart';
import 'package:dhbwstudentapp/schedule/ui/widgets/select_source_dialog.dart';
import 'package:dhbwstudentapp/ui/navigation/navigator_key.dart';
import 'package:dhbwstudentapp/ui/settings/select_theme_dialog.dart';
import 'package:dhbwstudentapp/ui/settings/donate_list_tile.dart';
import 'package:dhbwstudentapp/ui/settings/purchase_widget_list_tile.dart';
import 'package:dhbwstudentapp/ui/settings/viewmodels/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:kiwi/kiwi.dart';
import 'package:property_change_notifier/property_change_notifier.dart';
import 'package:url_launcher/url_launcher.dart';

// TODO: Cleanup ui generation code for the in app purchases
// TODO: Show a loading indicator and error messages right when the purchase button was pressed

///
/// Widget for the application settings route. Provides access to many settings
/// of the app
///
class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsViewModel settingsViewModel = SettingsViewModel(
      KiwiContainer().resolve(),
      KiwiContainer().resolve<TaskCallback>(NextDayInformationNotification.name)
          as NextDayInformationNotification,
      KiwiContainer().resolve(),
      KiwiContainer().resolve());

  @override
  Widget build(BuildContext context) {
    var widgets = <Widget>[];

    widgets.addAll(buildScheduleSourceSettings(context));
    widgets.addAll(buildDesignSettings(context));
    widgets.addAll(buildNotificationSettings(context));
    widgets.addAll(buildAboutSettings(context));
    widgets.add(buildDisclaimer(context));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actionsIconTheme: Theme.of(context).iconTheme,
        elevation: 0,
        iconTheme: Theme.of(context).iconTheme,
        title: Text(L.of(context).settingsPageTitle),
        toolbarTextStyle: Theme.of(context).textTheme.bodyMedium,
        titleTextStyle: Theme.of(context).textTheme.titleLarge,
      ),
      body: PropertyChangeProvider<SettingsViewModel, String>(
        value: settingsViewModel,
        child: ListView(
          children: widgets,
        ),
      ),
    );
  }

  Widget buildDisclaimer(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        L.of(context).disclaimer,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }

  List<Widget> buildAboutSettings(BuildContext context) {
    return [
      TitleListTile(title: L.of(context).settingsAboutTitle),
      PurchaseWidgetListTile(),
      DonateListTile(),
      ListTile(
        title: Text(L.of(context).settingsAbout),
        onTap: () {
          showAboutDialog(
            context: context,
            applicationIcon: Image.asset(
              "assets/app_icon.png",
              width: 75,
            ),
            applicationLegalese: L.of(context).applicationLegalese,
            applicationName: L.of(context).applicationName,
            applicationVersion: ApplicationVersion,
          );
        },
      ),
      ListTile(
        title: Text(L.of(context).settingsViewSourceCode),
        onTap: () {
          launchUrl(Uri.parse(ApplicationSourceCodeUrl));
        },
      ),
      const Divider(),
    ];
  }

  List<Widget> buildScheduleSourceSettings(BuildContext context) {
    return [
      TitleListTile(title: L.of(context).settingsScheduleSourceTitle),
      ListTile(
        title: Text(L.of(context).settingsSetupScheduleSource),
        onTap: () async {
          await SelectSourceDialog(
            KiwiContainer().resolve(),
            KiwiContainer().resolve(),
          ).show(context);
        },
      ),
      PropertyChangeConsumer<SettingsViewModel, String>(
        properties: const [
          "prettifySchedule",
        ],
        builder:
            (BuildContext context, SettingsViewModel? model, Set<String>? properties) {
          return SwitchListTile(
            title: Text(L.of(context).settingsPrettifySchedule),
            onChanged: model?.setPrettifySchedule,
            value: model?.prettifySchedule ?? false,
          );
        },
      ),
      ListTile(
        title: Text(L.of(context).settingsCalendarSync),
        onTap: () async {
          if (await CalendarAccess().requestCalendarPermission() ==
              CalendarPermission.PermissionDenied) {
            await showDialog(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      titleTextStyle: Theme.of(context).textTheme.titleLarge,
                      contentTextStyle: Theme.of(context).textTheme.bodyMedium,
                      title: Text(
                          L.of(context).dialogTitleCalendarAccessNotGranted),
                      content:
                          Text(L.of(context).dialogCalendarAccessNotGranted),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(L.of(context).dialogOk),
                        )
                      ],
                    ));
            return;
          }
          var isCalendarSyncEnabled = await KiwiContainer()
              .resolve<PreferencesProvider>()
              .isCalendarSyncEnabled();
          List<DateEntry> entriesToExport =
              KiwiContainer().resolve<ListDateEntries30d>().listDateEntries;
          await NavigatorKey.rootKey.currentState?.push(MaterialPageRoute(
              builder: (BuildContext context) => CalendarExportPage(
                    entriesToExport: entriesToExport,
                    isCalendarSyncWidget: true,
                    isCalendarSyncEnabled: isCalendarSyncEnabled,
                  ),
              settings: RouteSettings(name: "settings")));
        },
      ),
      const Divider(),
    ];
  }

  List<Widget> buildNotificationSettings(BuildContext context) {
    WorkSchedulerService? service = KiwiContainer().resolve<WorkSchedulerService>();
    if (service?.isSchedulingAvailable() ?? false) {
      return [
        TitleListTile(title: L.of(context).settingsNotificationsTitle),
        PropertyChangeConsumer<SettingsViewModel, String>(
          properties: const [
            "notifyAboutNextDay",
          ],
          builder:
              (BuildContext context, SettingsViewModel? model, Set<String>? properties) {
            return SwitchListTile(
              title: Text(L.of(context).settingsNotificationsNextDay),
              onChanged: model?.setNotifyAboutNextDay,
              value: model?.notifyAboutNextDay ?? false,
            );
          },
        ),
        PropertyChangeConsumer<SettingsViewModel, String>(
          properties: const [
            "notifyAboutScheduleChanges",
          ],
          builder:
              (BuildContext context, SettingsViewModel? model, Set<String>? properties) {
            return SwitchListTile(
              title: Text(L.of(context).settingsNotificationsScheduleChange),
              onChanged: model?.setNotifyAboutScheduleChanges,
              value: model?.notifyAboutScheduleChanges ?? false,
            );
          },
        ),
        const Divider(),
      ];
    } else {
      return [];
    }
  }

  List<Widget> buildDesignSettings(BuildContext context) {
    return [
      TitleListTile(title: L.of(context).settingsDesign),
      PropertyChangeConsumer<RootViewModel, String>(
        properties: const [
          "appTheme",
        ],
        builder: (BuildContext context, RootViewModel? model, Set<String>? properties) {
          return ListTile(
            title: Text(L.of(context).settingsDarkMode),
            onTap: () async {
              if (model != null) await SelectThemeDialog(model).show(context);
            },
            subtitle: Text({
              AppTheme.Dark: L.of(context).selectThemeDark,
              AppTheme.Light: L.of(context).selectThemeLight,
              AppTheme.System: L.of(context).selectThemeSystem,
            }[model?.appTheme] ?? ''),
          );
        },
      ),
      const Divider(),
    ];
  }

  @override
  void dispose() {
    super.dispose();
    settingsViewModel.dispose();
  }
}
