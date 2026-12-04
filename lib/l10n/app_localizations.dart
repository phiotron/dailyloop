import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Orbiday'**
  String get appTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @emptyToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today'**
  String get emptyToday;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @weekStart.
  ///
  /// In en, this message translates to:
  /// **'First day of week'**
  String get weekStart;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categorySport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get categorySport;

  /// No description provided for @categoryStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get categoryStudy;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categoryFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get categoryFinance;

  /// No description provided for @categoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get categoryHome;

  /// No description provided for @categoryMind.
  ///
  /// In en, this message translates to:
  /// **'Mind'**
  String get categoryMind;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @newHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get newHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @emptyHabits.
  ///
  /// In en, this message translates to:
  /// **'No habits yet. Tap + to create your first one.'**
  String get emptyHabits;

  /// No description provided for @emptyHabitsFiltered.
  ///
  /// In en, this message translates to:
  /// **'No habits in this category'**
  String get emptyHabitsFiltered;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @emptyArchived.
  ///
  /// In en, this message translates to:
  /// **'No archived habits'**
  String get emptyArchived;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get deleteCategoryConfirm;

  /// No description provided for @moveActivitiesTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No item uses this category.} =1{1 item uses this category. Move it to:} other{{count} items use this category. Move them to:}}'**
  String moveActivitiesTo(int count);

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @reorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get reorderHint;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get nameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most 60 characters'**
  String get nameTooLong;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get description;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @evaluation.
  ///
  /// In en, this message translates to:
  /// **'How to track'**
  String get evaluation;

  /// No description provided for @evalYesNo.
  ///
  /// In en, this message translates to:
  /// **'Yes or no'**
  String get evalYesNo;

  /// No description provided for @evalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get evalQuantity;

  /// No description provided for @evalDuration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get evalDuration;

  /// No description provided for @evalChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get evalChecklist;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @targetRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a target greater than 0'**
  String get targetRequired;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit (e.g. glasses)'**
  String get unit;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @condAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least'**
  String get condAtLeast;

  /// No description provided for @condExactly.
  ///
  /// In en, this message translates to:
  /// **'Exactly'**
  String get condExactly;

  /// No description provided for @condAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most'**
  String get condAtMost;

  /// No description provided for @checklistItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get checklistItems;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @itemTitle.
  ///
  /// In en, this message translates to:
  /// **'Item {index}'**
  String itemTitle(int index);

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeItem;

  /// No description provided for @checklistRequired.
  ///
  /// In en, this message translates to:
  /// **'Add 1 to 20 items, none empty'**
  String get checklistRequired;

  /// No description provided for @checklistMinDone.
  ///
  /// In en, this message translates to:
  /// **'Done when at least'**
  String get checklistMinDone;

  /// No description provided for @checklistAll.
  ///
  /// In en, this message translates to:
  /// **'all items'**
  String get checklistAll;

  /// No description provided for @checklistAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String checklistAtLeast(int count);

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// No description provided for @repeatWeekdays.
  ///
  /// In en, this message translates to:
  /// **'On days of the week'**
  String get repeatWeekdays;

  /// No description provided for @repeatMonthDays.
  ///
  /// In en, this message translates to:
  /// **'On days of the month'**
  String get repeatMonthDays;

  /// No description provided for @repeatEveryN.
  ///
  /// In en, this message translates to:
  /// **'Every N days'**
  String get repeatEveryN;

  /// No description provided for @repeatTimesPerPeriod.
  ///
  /// In en, this message translates to:
  /// **'Times per week or month'**
  String get repeatTimesPerPeriod;

  /// No description provided for @weekdaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get weekdaysRequired;

  /// No description provided for @monthDaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get monthDaysRequired;

  /// No description provided for @everyNLabel.
  ///
  /// In en, this message translates to:
  /// **'Every how many days (2–365)'**
  String get everyNLabel;

  /// No description provided for @intervalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 2 to 365'**
  String get intervalInvalid;

  /// No description provided for @timesLabel.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get timesLabel;

  /// No description provided for @timesInvalid.
  ///
  /// In en, this message translates to:
  /// **'At most 7 times a week or 31 times a month'**
  String get timesInvalid;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get perWeek;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @noEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get noEndDate;

  /// No description provided for @endDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'End date is before start date'**
  String get endDateInvalid;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get unarchive;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @archivedMessage.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedMessage;

  /// No description provided for @archivedHint.
  ///
  /// In en, this message translates to:
  /// **'Archived habits keep their history. Restore one to see it on Today again.'**
  String get archivedHint;

  /// No description provided for @deleteHabitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit and all its history?'**
  String get deleteHabitConfirm;

  /// No description provided for @scheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get scheduleDaily;

  /// No description provided for @scheduleEveryN.
  ///
  /// In en, this message translates to:
  /// **'Every {n} days'**
  String scheduleEveryN(int n);

  /// No description provided for @scheduleTimesWeek.
  ///
  /// In en, this message translates to:
  /// **'{k} times a week'**
  String scheduleTimesWeek(int k);

  /// No description provided for @scheduleTimesMonth.
  ///
  /// In en, this message translates to:
  /// **'{k} times a month'**
  String scheduleTimesMonth(int k);

  /// No description provided for @scheduleMonthDays.
  ///
  /// In en, this message translates to:
  /// **'Day {days} of each month'**
  String scheduleMonthDays(String days);

  /// No description provided for @scheduleOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get scheduleOnce;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get deleteTaskConfirm;

  /// No description provided for @subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks (optional)'**
  String get subtasks;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get repeatNone;

  /// No description provided for @taskDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get taskDate;

  /// No description provided for @taskTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get taskTime;

  /// No description provided for @noTime.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get noTime;

  /// No description provided for @unscheduled.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get unscheduled;

  /// No description provided for @startDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick a start date'**
  String get startDateRequired;

  /// No description provided for @createNew.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createNew;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDay;

  /// No description provided for @overdueDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Overdue · 1 day} other{Overdue · {count} days}}'**
  String overdueDays(int count);

  /// No description provided for @skipToday.
  ///
  /// In en, this message translates to:
  /// **'Skip this day'**
  String get skipToday;

  /// No description provided for @unskip.
  ///
  /// In en, this message translates to:
  /// **'Undo skip'**
  String get unskip;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @achieved.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get achieved;

  /// No description provided for @notAchieved.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get notAchieved;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @futureDay.
  ///
  /// In en, this message translates to:
  /// **'You can only record days up to today'**
  String get futureDay;

  /// No description provided for @addOne.
  ///
  /// In en, this message translates to:
  /// **'Add 1'**
  String get addOne;

  /// No description provided for @recordValue.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordValue;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'{value} of {target}'**
  String progress(String value, String target);

  /// No description provided for @itemsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} items'**
  String itemsDone(int done, int total);

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// No description provided for @filterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get filterOverdue;

  /// No description provided for @filterUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get filterUnscheduled;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// No description provided for @emptyTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks here'**
  String get emptyTasks;

  /// No description provided for @welcomeTitle1.
  ///
  /// In en, this message translates to:
  /// **'Build habits that stick'**
  String get welcomeTitle1;

  /// No description provided for @welcomeBody1.
  ///
  /// In en, this message translates to:
  /// **'Track yes-or-no habits, amounts, time or checklists, on the days you choose.'**
  String get welcomeBody1;

  /// No description provided for @welcomeTitle2.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get welcomeTitle2;

  /// No description provided for @welcomeBody2.
  ///
  /// In en, this message translates to:
  /// **'Habits and tasks for the day are together on the Today screen.'**
  String get welcomeBody2;

  /// No description provided for @welcomeTitle3.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone'**
  String get welcomeTitle3;

  /// No description provided for @welcomeBody3.
  ///
  /// In en, this message translates to:
  /// **'No account and no internet needed. Export a backup file whenever you want.'**
  String get welcomeBody3;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @removeReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get removeReminder;

  /// No description provided for @reminderNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get reminderNotification;

  /// No description provided for @reminderAlarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get reminderAlarm;

  /// No description provided for @channelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get channelReminders;

  /// No description provided for @channelAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get channelAlarms;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get actionSnooze;

  /// No description provided for @actionDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get actionDismiss;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @permNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications?'**
  String get permNotifTitle;

  /// No description provided for @permNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Orbiday uses notifications only to remind you at the times you set. Without them, reminders will not appear. You can still use the rest of the app.'**
  String get permNotifBody;

  /// No description provided for @permExactTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind on time?'**
  String get permExactTitle;

  /// No description provided for @permExactBody.
  ///
  /// In en, this message translates to:
  /// **'To remind you at the exact minute, Android needs the \"Alarms & reminders\" permission. Without it, reminders may arrive a few minutes late.'**
  String get permExactBody;

  /// No description provided for @permFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Show alarms on the lock screen?'**
  String get permFullTitle;

  /// No description provided for @permFullBody.
  ///
  /// In en, this message translates to:
  /// **'Alarms can fill the screen like a clock alarm. Without this permission, alarms appear as a pop-up notification instead.'**
  String get permFullBody;

  /// No description provided for @warnNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, reminders will not appear'**
  String get warnNotifications;

  /// No description provided for @warnExact.
  ///
  /// In en, this message translates to:
  /// **'Reminders may be a few minutes late'**
  String get warnExact;

  /// No description provided for @warnFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Alarms will show as a pop-up notification'**
  String get warnFullScreen;

  /// No description provided for @alarmFor.
  ///
  /// In en, this message translates to:
  /// **'Time for'**
  String get alarmFor;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get stats;

  /// No description provided for @statsLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get statsLast7;

  /// No description provided for @statsLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get statsLast30;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add habits or tasks to see statistics'**
  String get statsEmpty;

  /// No description provided for @statsTopStreaks.
  ///
  /// In en, this message translates to:
  /// **'Longest streaks'**
  String get statsTopStreaks;

  /// No description provided for @statsNoStreak.
  ///
  /// In en, this message translates to:
  /// **'No streaks yet'**
  String get statsNoStreak;

  /// No description provided for @doneOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String doneOfTotal(int done, int total);

  /// No description provided for @streakCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get streakCurrent;

  /// No description provided for @streakLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get streakLongest;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @streakWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String streakWeeks(int count);

  /// No description provided for @streakMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String streakMonths(int count);

  /// No description provided for @habitScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get habitScore;

  /// No description provided for @successRate.
  ///
  /// In en, this message translates to:
  /// **'Success rate'**
  String get successRate;

  /// No description provided for @rate7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get rate7;

  /// No description provided for @rate30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get rate30;

  /// No description provided for @rateAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rateAll;

  /// No description provided for @noRate.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get noRate;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @dayNotDue.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get dayNotDue;

  /// No description provided for @dayFuture.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get dayFuture;

  /// No description provided for @dayPending.
  ///
  /// In en, this message translates to:
  /// **'Today, not done yet'**
  String get dayPending;

  /// No description provided for @chartByDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get chartByDay;

  /// No description provided for @chartByWeek.
  ///
  /// In en, this message translates to:
  /// **'By week'**
  String get chartByWeek;

  /// No description provided for @chartTable.
  ///
  /// In en, this message translates to:
  /// **'Show as table'**
  String get chartTable;

  /// No description provided for @tableDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tableDate;

  /// No description provided for @tableValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get tableValue;

  /// No description provided for @tableDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tableDone;

  /// No description provided for @tableTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get tableTotal;

  /// No description provided for @chartSummary.
  ///
  /// In en, this message translates to:
  /// **'Chart, {count} bars, highest value {max}'**
  String chartSummary(int count, String max);

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String weekOf(String date);

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'View progress'**
  String get viewProgress;

  /// No description provided for @pomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoro;

  /// No description provided for @pomodoroStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get pomodoroStart;

  /// No description provided for @pomodoroStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get pomodoroStop;

  /// No description provided for @pomodoroNextPhase.
  ///
  /// In en, this message translates to:
  /// **'Next phase'**
  String get pomodoroNextPhase;

  /// No description provided for @pomodoroSkipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get pomodoroSkipBreak;

  /// No description provided for @phaseFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get phaseFocus;

  /// No description provided for @phaseShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get phaseShortBreak;

  /// No description provided for @phaseLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get phaseLongBreak;

  /// No description provided for @pomodoroSession.
  ///
  /// In en, this message translates to:
  /// **'Session {n}'**
  String pomodoroSession(int n);

  /// No description provided for @pomodoroSettings.
  ///
  /// In en, this message translates to:
  /// **'Durations (minutes)'**
  String get pomodoroSettings;

  /// No description provided for @pomodoroFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get pomodoroFocus;

  /// No description provided for @pomodoroShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get pomodoroShortBreak;

  /// No description provided for @pomodoroLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get pomodoroLongBreak;

  /// No description provided for @pomodoroSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions before long break'**
  String get pomodoroSessions;

  /// No description provided for @pomodoroHabit.
  ///
  /// In en, this message translates to:
  /// **'Add minutes to habit'**
  String get pomodoroHabit;

  /// No description provided for @pomodoroNoHabit.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get pomodoroNoHabit;

  /// No description provided for @pomodoroCredited.
  ///
  /// In en, this message translates to:
  /// **'Added {minutes} min'**
  String pomodoroCredited(int minutes);

  /// No description provided for @pomodoroDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get pomodoroDoneTitle;

  /// No description provided for @pomodoroDoneBody.
  ///
  /// In en, this message translates to:
  /// **'This phase has ended.'**
  String get pomodoroDoneBody;

  /// No description provided for @pomodoroFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get pomodoroFinished;

  /// No description provided for @pomodoroStartTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get pomodoroStartTimer;

  /// No description provided for @widgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String widgetLeft(int n);

  /// No description provided for @widgetAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get widgetAllDone;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'Creates a .dailyloop file to keep or move to another device'**
  String get backupExportHint;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a .dailyloop file you exported earlier'**
  String get backupRestoreHint;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your current data will be replaced by the contents of the backup file.'**
  String get restoreConfirm;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Data restored'**
  String get restoreDone;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged, in the wrong format or made by a newer Orbiday. Your current data was left untouched.'**
  String get restoreFailed;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the file'**
  String get exportFailed;

  /// No description provided for @csvExport.
  ///
  /// In en, this message translates to:
  /// **'Export history as CSV'**
  String get csvExport;

  /// No description provided for @csvExportHint.
  ///
  /// In en, this message translates to:
  /// **'Opens in Excel or Google Sheets'**
  String get csvExportHint;

  /// No description provided for @csvHabit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get csvHabit;

  /// No description provided for @csvTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get csvTask;

  /// No description provided for @csvDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get csvDone;

  /// No description provided for @csvNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get csvNotDone;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @pinLock.
  ///
  /// In en, this message translates to:
  /// **'PIN lock'**
  String get pinLock;

  /// No description provided for @pinLockHintOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get pinLockHintOff;

  /// No description provided for @pinLockHintOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get pinLockHintOn;

  /// No description provided for @pinChange.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get pinChange;

  /// No description provided for @pinDisable.
  ///
  /// In en, this message translates to:
  /// **'Turn off PIN lock'**
  String get pinDisable;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get enterCurrentPin;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get wrongPin;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'Set a 4-digit PIN'**
  String get newPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get confirmPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two entries do not match'**
  String get pinMismatch;

  /// No description provided for @pinWarning.
  ///
  /// In en, this message translates to:
  /// **'The PIN only keeps curious people out of the app; it does not encrypt your data. If you forget it, the only way back in is to erase all data.'**
  String get pinWarning;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN'**
  String get forgotPin;

  /// No description provided for @forgotPinBody.
  ///
  /// In en, this message translates to:
  /// **'If you forgot the PIN, the only option is to erase all data on this device and start over. Data you exported to a backup file can be restored.'**
  String get forgotPinBody;

  /// No description provided for @digit.
  ///
  /// In en, this message translates to:
  /// **'Digit {d}'**
  String digit(String d);

  /// No description provided for @pinProgress.
  ///
  /// In en, this message translates to:
  /// **'{n} of 4 digits entered'**
  String pinProgress(int n);

  /// No description provided for @keypadBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get keypadBackspace;

  /// No description provided for @lockedOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open app (PIN required)'**
  String get lockedOpenApp;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get deleteAll;

  /// No description provided for @deleteAllHint.
  ///
  /// In en, this message translates to:
  /// **'Deletes habits, tasks, history, reminders, settings and the PIN'**
  String get deleteAllHint;

  /// No description provided for @deleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'All habits, tasks, history, reminders and settings will be erased from this device. This cannot be undone.'**
  String get deleteAllConfirm;

  /// No description provided for @deleteAllConfirm2.
  ///
  /// In en, this message translates to:
  /// **'Really erase everything? Export a backup first if you still need your data.'**
  String get deleteAllConfirm2;

  /// No description provided for @deleteAllDone.
  ///
  /// In en, this message translates to:
  /// **'All data erased'**
  String get deleteAllDone;

  /// No description provided for @allDoneForToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get allDoneForToday;

  /// No description provided for @welcomePageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of 3'**
  String welcomePageOf(int n);

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @scoreHelper.
  ///
  /// In en, this message translates to:
  /// **'Score blends your whole history; recent days count more, so one missed day moves it only a little.'**
  String get scoreHelper;

  /// No description provided for @scoreNewHabit.
  ///
  /// In en, this message translates to:
  /// **'Your score grows as you record days. Recent days count more.'**
  String get scoreNewHabit;

  /// No description provided for @chartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Record a few days to see the chart.'**
  String get chartEmpty;

  /// No description provided for @iphoneAlarmNote.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, alarms arrive as time-sensitive notifications.'**
  String get iphoneAlarmNote;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @tasksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks} =1{1 task} other{{count} tasks}}'**
  String tasksCount(int count);

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @doneSection.
  ///
  /// In en, this message translates to:
  /// **'Done · {count}'**
  String doneSection(int count);

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get newBadge;

  /// No description provided for @checklistDoneWhen.
  ///
  /// In en, this message translates to:
  /// **'Done when at least {count} items'**
  String checklistDoneWhen(int count);

  /// No description provided for @chartMax.
  ///
  /// In en, this message translates to:
  /// **'max {value}'**
  String chartMax(String value);

  /// No description provided for @catIconHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get catIconHeart;

  /// No description provided for @catIconDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get catIconDumbbell;

  /// No description provided for @catIconRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get catIconRunning;

  /// No description provided for @catIconMeditation.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get catIconMeditation;

  /// No description provided for @catIconSpa.
  ///
  /// In en, this message translates to:
  /// **'Spa'**
  String get catIconSpa;

  /// No description provided for @catIconWater.
  ///
  /// In en, this message translates to:
  /// **'Glass of water'**
  String get catIconWater;

  /// No description provided for @catIconFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catIconFood;

  /// No description provided for @catIconSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get catIconSleep;

  /// No description provided for @catIconMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get catIconMedicine;

  /// No description provided for @catIconStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get catIconStudy;

  /// No description provided for @catIconBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get catIconBook;

  /// No description provided for @catIconLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get catIconLanguage;

  /// No description provided for @catIconWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get catIconWork;

  /// No description provided for @catIconComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get catIconComputer;

  /// No description provided for @catIconSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get catIconSavings;

  /// No description provided for @catIconHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catIconHome;

  /// No description provided for @catIconCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get catIconCleaning;

  /// No description provided for @catIconFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get catIconFamily;

  /// No description provided for @catIconPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get catIconPets;

  /// No description provided for @catIconMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get catIconMusic;

  /// No description provided for @catIconArt.
  ///
  /// In en, this message translates to:
  /// **'Art'**
  String get catIconArt;

  /// No description provided for @catIconNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get catIconNature;

  /// No description provided for @catIconOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catIconOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
