// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SmartMMS';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get remove => 'Remove';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get networkError =>
      'Could not reach the website. Check the internet connection and the website address.';

  @override
  String get copied => 'Copied.';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusNever => 'Never connected';

  @override
  String get noCompartment => 'No compartment';

  @override
  String compartmentChip(String n) {
    return 'Comp. $n';
  }

  @override
  String get insulin => 'Insulin';

  @override
  String snoozedTimes(String n) {
    return 'Snoozed $n×';
  }

  @override
  String atTime(String time) {
    return 'at $time';
  }

  @override
  String get never => 'never';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(String n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(String n) {
    return '$n h ago';
  }

  @override
  String get daySun => 'Sun';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get everyDay => 'Every day';

  @override
  String get noDays => 'No days';

  @override
  String get mealAny => 'Any time';

  @override
  String get mealBefore => 'Before meal';

  @override
  String get mealAfter => 'After meal';

  @override
  String get insulinRapid => 'Rapid-acting';

  @override
  String get insulinShort => 'Short-acting';

  @override
  String get insulinIntermediate => 'Intermediate';

  @override
  String get insulinLong => 'Long-acting';

  @override
  String get insulinMixed => 'Mixed';

  @override
  String get diabetesType1 => 'Type 1';

  @override
  String get diabetesType2 => 'Type 2';

  @override
  String get diabetesGestational => 'Gestational';

  @override
  String get diabetesOther => 'Other';

  @override
  String get ctxFasting => 'Fasting';

  @override
  String get ctxBeforeMeal => 'Before meal';

  @override
  String get ctxAfterMeal => 'After meal';

  @override
  String get ctxBedtime => 'Bedtime';

  @override
  String get ctxRandom => 'Any other time';

  @override
  String get relMother => 'Mother';

  @override
  String get relFather => 'Father';

  @override
  String get relSon => 'Son';

  @override
  String get relDaughter => 'Daughter';

  @override
  String get relGrandmother => 'Grandmother';

  @override
  String get relGrandfather => 'Grandfather';

  @override
  String get relBrother => 'Brother';

  @override
  String get relSister => 'Sister';

  @override
  String get relHusband => 'Husband';

  @override
  String get relWife => 'Wife';

  @override
  String get relOther => 'Other';

  @override
  String unitsValue(String n) {
    return '$n units';
  }

  @override
  String get owner => 'Owner';

  @override
  String get familyLogin => 'Family login';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get bangla => 'বাংলা';

  @override
  String get loginTitle => 'Log in to your family account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get typeEmail => 'Type your email address.';

  @override
  String get typePassword => 'Type your password.';

  @override
  String get logIn => 'Log in';

  @override
  String get websiteAddress => 'Website address';

  @override
  String get websiteHelper =>
      'Test builds only. The real app has the website built in.';

  @override
  String get appNotConfigured =>
      'This copy of the app was made without the website address. Please get the app again from the company.';

  @override
  String get typeWebsite => 'Type the website address.';

  @override
  String get loginHelp =>
      'No account yet? Ask the company for one. Forgot your password? The family owner can give you a new one under Family logins, or call support.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginEnded => 'Your login has ended. Please log in again.';

  @override
  String get changePassword => 'Change password';

  @override
  String get logOut => 'Log out';

  @override
  String get tempPasswordNotice =>
      'You are using a temporary password. Choose your own password to continue.';

  @override
  String get temporaryPassword => 'Temporary password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get newPasswordHelper => 'At least 8 characters.';

  @override
  String get typeCurrentPassword => 'Type your current password.';

  @override
  String get min8 => 'Use at least 8 characters.';

  @override
  String get newPasswordAgain => 'New password again';

  @override
  String get passwordsDiffer => 'The two new passwords are not the same.';

  @override
  String get saveNewPassword => 'Save new password';

  @override
  String get passwordChanged => 'Your password was changed.';

  @override
  String get navHome => 'Home';

  @override
  String get navMedicines => 'Medicines';

  @override
  String get navMembers => 'Members';

  @override
  String get navHistory => 'History';

  @override
  String get navMore => 'More';

  @override
  String get boxes => 'Boxes';

  @override
  String get boxesSubtitle => 'Online status, settings, test the box';

  @override
  String get diabetesCare => 'Diabetes care';

  @override
  String get diabetesSubtitle => 'Glucose log, insulin schedule';

  @override
  String get familyLogins => 'Family logins';

  @override
  String get familyLoginsSubtitle => 'Give relatives their own login';

  @override
  String get profile => 'Profile';

  @override
  String get profileSubtitle => 'Your name and password';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsOn => 'On: missed doses, temperature, box offline';

  @override
  String get notificationsDenied =>
      'Off. Allow notifications for SmartMMS in the phone settings.';

  @override
  String get notificationsNotSetUp => 'Not set up in this app version.';

  @override
  String get notificationsTurnOn => 'Turn on';

  @override
  String get notificationChannelName => 'Alerts';

  @override
  String get notificationChannelDesc =>
      'Missed doses, storage temperature and box offline';

  @override
  String get logOutQuestion => 'Log out?';

  @override
  String get logOutMessage =>
      'You will need your email and password to log in again.';

  @override
  String get addMedicine => 'Add medicine';

  @override
  String get noProblems => 'No problems right now.';

  @override
  String get addFirstMember => 'Add the first member';

  @override
  String get addFirstMemberMessage =>
      'Add the person who takes the medicines, then give them a box.';

  @override
  String get addMember => 'Add member';

  @override
  String get diabetic => 'Diabetic';

  @override
  String get noBoxYet => 'No box yet';

  @override
  String lastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String get temperatureAlarm => 'Temperature alarm';

  @override
  String get clockNotSet => 'Clock not set';

  @override
  String get noMedicinesToday => 'No medicines today.';

  @override
  String takenCount(String taken, String total) {
    return '$taken/$total taken';
  }

  @override
  String get noMembersYet => 'No members yet';

  @override
  String get noMembersMessage =>
      'Add the people in your family who take medicines.';

  @override
  String removeMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String removeMemberMessage(String name) {
    return 'This deletes $name\'s medicines, dose times and history. The box stays with your family and becomes free.';
  }

  @override
  String memberRemoved(String name) {
    return '$name was removed.';
  }

  @override
  String yearsOld(String n) {
    return '$n years';
  }

  @override
  String get general => 'General';

  @override
  String diabeticType(String type) {
    return 'Diabetic $type';
  }

  @override
  String boxInfo(String serial, String n) {
    return '$serial · $n compartments';
  }

  @override
  String get editMember => 'Edit member';

  @override
  String get name => 'Name';

  @override
  String get typeName => 'Type a name.';

  @override
  String get relationOptional => 'Relation (optional)';

  @override
  String get relationHint => 'Mother, Father, Grandmother…';

  @override
  String get ageOptional => 'Age (optional)';

  @override
  String get colour => 'Colour';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get diabeticMember => 'Diabetic member';

  @override
  String get diabeticMemberHelp =>
      'Shows the Diabetes care pages: glucose log and insulin.';

  @override
  String get diabetesTypeLabel => 'Diabetes type';

  @override
  String get chooseDiabetesType => 'Choose the diabetes type.';

  @override
  String get targetLow => 'Target low (mg/dL)';

  @override
  String get targetHigh => 'Target high (mg/dL)';

  @override
  String get box => 'Box';

  @override
  String get noFreeBox => 'Your family has no free box right now.';

  @override
  String get noBox => 'No box';

  @override
  String get saveChanges => 'Save changes';

  @override
  String memberAdded(String name) {
    return '$name was added.';
  }

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String addFor(String name) {
    return 'Add for $name';
  }

  @override
  String get addMemberFirst => 'Add a member first';

  @override
  String get medicinesBelongMessage =>
      'Medicines belong to a member of your family.';

  @override
  String noMedicinesFor(String name) {
    return 'No medicines for $name yet';
  }

  @override
  String get switchedOff => 'Switched off';

  @override
  String get weekAtGlance => 'The week at a glance';

  @override
  String get time => 'Time';

  @override
  String get testBox => 'Test box';

  @override
  String get testSent =>
      'Test sent. The box beeps and lights each compartment at its next check-in.';

  @override
  String noBoxForMember(String name) {
    return '$name has no box yet. Give a box on the Members page so it can remind them.';
  }

  @override
  String insulinWithType(String type) {
    return 'Insulin $type';
  }

  @override
  String get offWord => 'off';

  @override
  String get onWord => 'on';

  @override
  String get stepWho => 'Who';

  @override
  String get stepMedicine => 'Medicine';

  @override
  String get stepCompartment => 'Compartment';

  @override
  String get stepTimes => 'Times';

  @override
  String get stepDaysDose => 'Days and dose';

  @override
  String get stepCheck => 'Check';

  @override
  String stepTitle(String n, String total, String title) {
    return 'Step $n of $total: $title';
  }

  @override
  String get chooseWho => 'Choose who takes this medicine.';

  @override
  String get typeMedicineName => 'Type the medicine name.';

  @override
  String get chooseInsulinType => 'Choose the insulin type.';

  @override
  String get chooseCompartment =>
      'Choose a compartment (or \"No compartment\").';

  @override
  String get addOneTime => 'Add at least one time.';

  @override
  String get chooseOneDay => 'Choose at least one day.';

  @override
  String get typeUnits => 'Type the insulin units (0.5 to 300).';

  @override
  String get typeDose => 'Type the dose, for example \"1 tablet\".';

  @override
  String get endBeforeStart => 'The end date cannot be before the start date.';

  @override
  String get medicineSaved => 'Medicine saved';

  @override
  String get medicineName => 'Medicine name';

  @override
  String get strengthOptional => 'Strength (optional)';

  @override
  String get tabletOrOther => 'Tablet or other';

  @override
  String get insulinTypeLabel => 'Insulin type';

  @override
  String get whichCompartment => 'Which compartment lights up?';

  @override
  String get emptyCompartment => 'Empty';

  @override
  String get reminderOnly => 'Reminder only, no light';

  @override
  String memberHasNoBox(String name) {
    return '$name has no box yet';
  }

  @override
  String compartmentN(String n) {
    return 'Compartment $n';
  }

  @override
  String get whenBeep => 'When should the box beep? One dose time per chip.';

  @override
  String get days => 'Days';

  @override
  String get insulinUnits => 'Insulin units';

  @override
  String get unitsSuffix => 'units';

  @override
  String get noDoseAdvice =>
      'Type the units from the doctor\'s prescription. SmartMMS does not give dose advice.';

  @override
  String get dose => 'Dose';

  @override
  String get doseDefault => '1 tablet';

  @override
  String get meal => 'Meal';

  @override
  String get startOptional => 'Start (optional)';

  @override
  String get endOptional => 'End (optional)';

  @override
  String get notSet => 'Not set';

  @override
  String get who => 'Who';

  @override
  String get kind => 'Kind';

  @override
  String get compartment => 'Compartment';

  @override
  String get times => 'Times';

  @override
  String get dates => 'Dates';

  @override
  String get nowWord => 'now';

  @override
  String get noEnd => 'no end';

  @override
  String get andWord => 'and';

  @override
  String summaryNoBox(String name, String times) {
    return '$name has no box yet. Once a box is given it will beep at $times.';
  }

  @override
  String summaryNoSlot(String name, String times) {
    return '$name\'s box will beep at $times.';
  }

  @override
  String summarySlot(String name, String times, String slot) {
    return '$name\'s box will beep at $times and light compartment $slot.';
  }

  @override
  String get morning => 'Morning';

  @override
  String get noon => 'Noon';

  @override
  String get evening => 'Evening';

  @override
  String get night => 'Night';

  @override
  String get chooseTime => 'Choose time';

  @override
  String get otherTime => 'Other time';

  @override
  String get noTimeYet => 'No time chosen yet.';

  @override
  String get editMedicine => 'Edit medicine';

  @override
  String get medicineOffNotice =>
      'This medicine is switched off. The box does not remind for it.';

  @override
  String switchOffTitle(String name) {
    return 'Switch off $name?';
  }

  @override
  String get switchOffMessage =>
      'The box stops reminding. The history stays. You can switch it on again later.';

  @override
  String get switchOff => 'Switch off';

  @override
  String get switchOn => 'Switch on';

  @override
  String switchedOffMsg(String name) {
    return '$name was switched off.';
  }

  @override
  String switchedOnMsg(String name) {
    return '$name was switched on.';
  }

  @override
  String deleteMedicineTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteMedicineMessage =>
      'This deletes the medicine, its dose times AND its history. To keep the history, use \"Switch off\" instead.';

  @override
  String deletedMsg(String name) {
    return '$name was deleted.';
  }

  @override
  String deleteTimeTitle(String time) {
    return 'Delete the $time dose time?';
  }

  @override
  String get deleteTimeMessage =>
      'Its history is deleted too. To keep it, switch the time off instead.';

  @override
  String get doseTimes => 'Dose times';

  @override
  String get addTimes => 'Add times';

  @override
  String get noDoseTimes => 'No dose times yet.';

  @override
  String get stopMedicine => 'Stop this medicine';

  @override
  String get stopMedicineHelp =>
      'Switch off keeps the history. Delete removes the medicine and its history for good.';

  @override
  String get switchOnAgain => 'Switch on again';

  @override
  String get addDoseTimes => 'Add dose times';

  @override
  String get editDoseTime => 'Edit dose time';

  @override
  String get doseTimeRemoved => 'This dose time was removed.';

  @override
  String get chooseATime => 'Choose a time.';

  @override
  String get typeTheUnits => 'Type the insulin units.';

  @override
  String get typeTheDose => 'Type the dose.';

  @override
  String get doseTimesSaved => 'Dose times saved.';

  @override
  String get noBoxMessage =>
      'The company gives your family its boxes. Call support if you are waiting for one.';

  @override
  String get giveBoxTo => 'Give this box to';

  @override
  String givenTo(String name) {
    return 'The box was given to $name.';
  }

  @override
  String takeAwayTitle(String name) {
    return 'Take the box away from $name?';
  }

  @override
  String takeAwayMessage(String name) {
    return 'The box stops reminding $name. It stays with your family and can be given to someone else.';
  }

  @override
  String get takeAway => 'Take away';

  @override
  String get boxFree => 'The box is free now.';

  @override
  String get notGiven => 'Not given to anyone yet';

  @override
  String get compartments => 'Compartments';

  @override
  String get lastSeenLabel => 'Last seen';

  @override
  String get wifiSignal => 'Wi-Fi signal';

  @override
  String get firmware => 'Firmware';

  @override
  String get clock => 'Clock';

  @override
  String get clockCorrect => 'Correct';

  @override
  String get temperature => 'Temperature';

  @override
  String safeRange(String min, String max) {
    return 'safe $min–$max °C';
  }

  @override
  String get settings => 'Settings';

  @override
  String settingsSummary(
    String snooze,
    String missed,
    String buzzer,
    String sync,
  ) {
    return 'Snooze $snooze min · missed after $missed min · buzzer $buzzer · check-in every $sync s';
  }

  @override
  String get testWaiting =>
      'Test is waiting for the box. It runs at the box\'s next check-in.';

  @override
  String get giveTo => 'Give to…';

  @override
  String takeAwayFrom(String name) {
    return 'Take away from $name';
  }

  @override
  String get guideWifi => 'Wi-Fi';

  @override
  String get guideWifiText =>
      'We set up the Wi-Fi for you. Plug the box in at home and wait until it shows Online here (about a minute). If it stays offline, check that the home Wi-Fi works, then call support.';

  @override
  String get guideButtons => 'The two buttons';

  @override
  String get guideConfirm =>
      '• Confirm: the medicine was taken. The light goes off and the green light shows.';

  @override
  String get guideSnooze => '• Snooze: remind again a little later.';

  @override
  String get guideReset =>
      '• Hold both buttons for 15 seconds: factory reset (only when support asks).';

  @override
  String get guideLights => 'What the lights mean';

  @override
  String get guideLight1 =>
      '• Yellow light at a compartment: take the medicine from THIS compartment now.';

  @override
  String get guideLight2 => '• Yellow fast blink: insulin time.';

  @override
  String get guideLight3 => '• Yellow slow blink: snoozed.';

  @override
  String get guideLight4 => '• Green: taken, thank you.';

  @override
  String get guideLight5 => '• Red: a dose was missed.';

  @override
  String get guideLight6 =>
      '• Red double blink: the storage temperature is outside the safe range.';

  @override
  String get guideLight7 =>
      '• Blue light blinking on the board: the box is offline (reminders still work).';

  @override
  String get boxSettings => 'Box settings';

  @override
  String get timezone => 'Timezone';

  @override
  String currentOffset(String n) {
    return 'Current (UTC offset $n min)';
  }

  @override
  String get snooze => 'Snooze';

  @override
  String get minutes => 'minutes';

  @override
  String get seconds => 'seconds';

  @override
  String get snoozeHelp => '1 to 30 minutes.';

  @override
  String get missedAfter => 'Missed after';

  @override
  String get missedHelp => '5 to 240 minutes, longer than the snooze.';

  @override
  String get checkIn => 'Check-in every';

  @override
  String get checkInHelp => '15 to 600 seconds.';

  @override
  String get buzzer => 'Buzzer';

  @override
  String get buzzerHelp => 'Beep when it is time. Off = lights only.';

  @override
  String get watchTemp => 'Watch the storage temperature';

  @override
  String get watchTempHelp =>
      'Insulin is usually kept between 2 and 8 °C. Follow the medicine leaflet.';

  @override
  String get lowestSafe => 'Lowest safe';

  @override
  String get highestSafe => 'Highest safe';

  @override
  String get compartmentNames => 'Compartment names';

  @override
  String get compartmentNamesHelp =>
      'Only for people. The box lights the compartment by its number.';

  @override
  String get saveSettings => 'Save settings';

  @override
  String get settingsSaved =>
      'Settings saved. The box reads them at its next check-in.';

  @override
  String get downloadCsv => 'Download CSV';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get everyone => 'Everyone';

  @override
  String get everyStatus => 'Every status';

  @override
  String get statusTaken => 'Taken';

  @override
  String get statusMissed => 'Missed';

  @override
  String get statusSnoozed => 'Snoozed';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get waitingSnoozed => 'Waiting / snoozed';

  @override
  String get takenOnTime => 'Taken on time';

  @override
  String get noDosesPeriod => 'No doses in this period';

  @override
  String get previous => 'Previous';

  @override
  String get nextPage => 'Next';

  @override
  String pageOf(String n, String total) {
    return 'Page $n of $total';
  }

  @override
  String get disclaimer =>
      'SmartMMS is a reminder and logging tool. It does not calculate or recommend insulin doses and is not a medical device. Follow your doctor\'s prescription.';

  @override
  String get noDiabeticMember => 'No diabetic member';

  @override
  String get noDiabeticMessage =>
      'Mark a member as \"Diabetic member\" on the Members page to use these pages.';

  @override
  String get noReadingYet => 'No glucose reading yet';

  @override
  String latestValue(String value, String date, String time) {
    return 'Latest $value mg/dL · $date $time';
  }

  @override
  String get overview => 'Overview';

  @override
  String get glucoseLog => 'Glucose log';

  @override
  String get glucoseFab => 'Glucose';

  @override
  String get latestGlucose => 'Latest glucose';

  @override
  String get noReadingAddFirst =>
      'No reading yet. Tap \"+ Glucose\" to add the first one.';

  @override
  String target(String low, String high) {
    return 'Target $low–$high mg/dL';
  }

  @override
  String get todayInsulin => 'Today: insulin';

  @override
  String get noInsulinToday => 'No insulin today.';

  @override
  String get todayOther => 'Today: tablets and other';

  @override
  String get noOtherToday => 'No other medicines today.';

  @override
  String get insulinStorage => 'Insulin storage';

  @override
  String get nowLabel => 'Now';

  @override
  String get safeRangeLabel => 'Safe range';

  @override
  String get average => 'Average';

  @override
  String lastNDays(String n) {
    return 'last $n days';
  }

  @override
  String get inRange => 'In range';

  @override
  String get readings => 'Readings';

  @override
  String get low => 'Low';

  @override
  String get high => 'High';

  @override
  String get lowestHighest => 'Lowest–highest';

  @override
  String get inRangeExplain =>
      '\"In range\" = share of readings between the member\'s targets.';

  @override
  String get deleteReadingTitle => 'Delete this reading?';

  @override
  String daysN(String n) {
    return '$n days';
  }

  @override
  String get glucoseChartTitle => 'Glucose (mg/dL)';

  @override
  String get noReadingsPeriod => 'No readings in this period.';

  @override
  String byName(String name) {
    return 'by $name';
  }

  @override
  String get addInsulin => 'Add insulin';

  @override
  String get noInsulinYet => 'No insulin yet';

  @override
  String diabetesCareOf(String name) {
    return 'Diabetes care · $name';
  }

  @override
  String get addReading => 'Add glucose reading';

  @override
  String get editReading => 'Edit glucose reading';

  @override
  String get typeGlucose => 'Type the glucose value in mg/dL.';

  @override
  String get glucose => 'Glucose';

  @override
  String get whenMeasured => 'When measured';

  @override
  String get dateTime => 'Date and time';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get saveReading => 'Save reading';

  @override
  String readingSaved(String value) {
    return '$value mg/dL saved.';
  }

  @override
  String get loginsNotice =>
      'Give each relative their own login. They can see and change medicines, but only you can manage logins, remove members and take boxes away.';

  @override
  String get addLogin => 'Add a login';

  @override
  String get loginCreated => 'Login created';

  @override
  String get newTempPassword => 'New temporary password';

  @override
  String get shownOnce => 'This password is shown only once. Send it now.';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get loginOn => 'On';

  @override
  String switchOffLoginTitle(String name) {
    return 'Switch off $name\'s login?';
  }

  @override
  String switchOffLoginMessage(String name) {
    return '$name is logged out at once, on the website and in the app.';
  }

  @override
  String resetTitle(String name) {
    return 'New temporary password for $name?';
  }

  @override
  String resetMessage(String name) {
    return '$name is logged out and must choose a new password at the next login.';
  }

  @override
  String get makeNewPassword => 'Make new password';

  @override
  String get tempPasswordOptional => 'Temporary password (optional)';

  @override
  String get tempPasswordHelper => 'Leave empty and one is made for you.';

  @override
  String get createLogin => 'Create login';

  @override
  String get scanPrescription => 'Scan a prescription';

  @override
  String get typeItIn => 'Type it in';

  @override
  String get addMedicineHow => 'How do you want to add?';

  @override
  String get scanSubtitle =>
      'Take a photo. The app reads the medicines, you check them.';

  @override
  String get typeSubtitle => 'Step by step, one medicine at a time.';

  @override
  String get scanWhose => 'Whose prescription is it?';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photoTips =>
      'Lay the prescription flat in good light, with the whole page in the photo.';

  @override
  String get readingPrescription => 'Reading the prescription…';

  @override
  String get readingTakesTime => 'This can take up to a minute.';

  @override
  String get scanConsentTitle => 'Before the first scan';

  @override
  String get scanConsentText =>
      'The photo is sent to the SmartMMS website and read by an AI service (Claude, by Anthropic). The photo is not stored. Nothing is added until you check it.';

  @override
  String get iUnderstand => 'I understand';

  @override
  String get checkTitle => 'Check the medicines';

  @override
  String get checkEvery =>
      'Check every medicine against the prescription before adding. SmartMMS can misread handwriting.';

  @override
  String prescriptionSays(String text) {
    return 'Prescription says: $text';
  }

  @override
  String get checkThis => 'Check this';

  @override
  String get noMedicinesFound =>
      'No medicines found. Add them by hand while looking at the photo.';

  @override
  String get addByHand => 'Add a medicine by hand';

  @override
  String get timesOfDay => 'Clock times';

  @override
  String get compartmentsTitle => 'Compartment for each time';

  @override
  String get amount => 'Amount';

  @override
  String get unitLabel => 'Unit';

  @override
  String get unitTablet => 'tablet';

  @override
  String get unitCapsule => 'capsule';

  @override
  String get unitMl => 'ml';

  @override
  String get unitTeaspoon => 'teaspoon';

  @override
  String get unitUnits => 'units';

  @override
  String get unitDrops => 'drops';

  @override
  String get unitPuffs => 'puffs';

  @override
  String get unitSachet => 'sachet';

  @override
  String get unitOther => 'dose';

  @override
  String get durationDays => 'How many days';

  @override
  String get ongoingLabel => 'Ongoing (চলবে)';

  @override
  String get insulinUnknown => 'Not sure';

  @override
  String addNMedicines(String n) {
    return 'Add $n medicines';
  }

  @override
  String get addingMedicines => 'Adding medicines…';

  @override
  String addedResult(String n) {
    return 'Added: $n';
  }

  @override
  String get notAddedResult => 'Not added:';

  @override
  String get nothingSelected => 'Choose at least one medicine.';

  @override
  String get typeNameForAll => 'Type the name of every chosen medicine.';

  @override
  String chooseTimeFor(String name) {
    return '$name: choose at least one time of day.';
  }

  @override
  String typeAmountFor(String name) {
    return '$name: type the amount for every chosen time.';
  }

  @override
  String insulinUnitsFor(String name) {
    return '$name: insulin amounts must be numbers of units.';
  }

  @override
  String chooseInsulinFor(String name) {
    return '$name: choose the insulin type.';
  }

  @override
  String get tapToZoom => 'Tap the photo to zoom';

  @override
  String get retakePhoto => 'Take another photo';

  @override
  String get isInsulin => 'This is insulin';

  @override
  String get startsToday =>
      'Starts today. With days written, it ends by itself.';

  @override
  String get memberLogin => 'Member login';

  @override
  String get loginFor => 'This login is for';

  @override
  String get wholeFamily => 'The whole family';

  @override
  String onlyOneMember(String name) {
    return 'Only $name (sees and manages only their own medicines)';
  }

  @override
  String get loginForMemberHelp =>
      'A member login sees and manages only that member. It cannot see other members or add logins.';

  @override
  String forMember(String name) {
    return 'For $name';
  }

  @override
  String get giveOwnLoginThisPerson => 'Give this person their own login';

  @override
  String get ownLoginHelp =>
      'Optional. With their own email and password they see and manage only their own medicines, not the rest of the family.';

  @override
  String get loginEmailLabel => 'Their email';

  @override
  String get loginTempPasswordLabel => 'Temporary password (optional)';

  @override
  String get loginTempPasswordHelp =>
      'Leave empty and one is made for you. They choose their own at the first login.';

  @override
  String hasOwnLogin(String email, String state) {
    return 'Own login: $email ($state)';
  }

  @override
  String get hasOwnLoginManage => 'Manage it under More → Family logins.';

  @override
  String memberAddedWithLogin(String name) {
    return '$name was added with their own login.';
  }

  @override
  String get yourName => 'Your name';

  @override
  String get saveName => 'Save name';

  @override
  String get nameSaved => 'Your name was saved.';

  @override
  String get familyLabel => 'Family';

  @override
  String get role => 'Role';

  @override
  String get website => 'Website';

  @override
  String get changeEmailHelp =>
      'To change your email, ask the family owner or the company.';

  @override
  String get doseActionTaken => 'Taken';

  @override
  String get doseActionMissed => 'Missed';

  @override
  String get doseTakenLate => 'Taken late';

  @override
  String get doseMarkedTaken => 'Marked as taken. Good job!';

  @override
  String get doseMarkedMissed => 'Marked as missed.';

  @override
  String get doseActionFailed => 'Could not save. Open SmartMMS and try again.';

  @override
  String get doseChannelName => 'Medicine reminders';

  @override
  String get doseChannelDesc => 'A reminder when it is time to take a medicine';

  @override
  String get reminders => 'Medicine reminders';

  @override
  String get remindersSubtitle => 'Sound, test and home screen widget';

  @override
  String get reminderEnable => 'Remind me when it is time';

  @override
  String get reminderEnableHelp =>
      'A notification with Taken and Missed buttons appears when a dose is due.';

  @override
  String get reminderSound => 'Sound';

  @override
  String get reminderSoundHelp => 'Play a sound with the reminder';

  @override
  String get reminderVibrate => 'Vibration';

  @override
  String get reminderSoundChoose => 'Choose the sound';

  @override
  String get soundDefault => 'Phone default';

  @override
  String get soundAlarm => 'Alarm (loud)';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundBell => 'Bell';

  @override
  String get soundBeep => 'Beep';

  @override
  String get reminderTest => 'Send a test reminder';

  @override
  String get reminderTestTitle => 'Test reminder';

  @override
  String get reminderTestBody =>
      'This is how your medicine reminder looks and sounds.';

  @override
  String get reminderBoxNote =>
      'The box and this phone control the same doses. Press Taken here and the box stops buzzing at its next check-in (about a minute). Press the box button and this phone updates too.';

  @override
  String get widgetSection => 'Home screen widget';

  @override
  String get widgetHelp =>
      'Shows the medicine that is due, with Taken and Missed buttons. You can also add it yourself: long-press the home screen, then Widgets, then SmartMMS.';

  @override
  String get widgetAdd => 'Add to home screen';

  @override
  String get widgetAddManual =>
      'Your phone cannot add it from here. Long-press the home screen, then Widgets, then SmartMMS.';

  @override
  String get widgetNone => 'No medicine due now';

  @override
  String get widgetDue => 'Time for medicine';

  @override
  String get widgetNext => 'Next medicine';

  @override
  String get widgetAllDone => 'All done for today';

  @override
  String get widgetGood => 'Good! Everything was taken.';

  @override
  String widgetSomeMissed(String n) {
    return '$n missed today';
  }

  @override
  String widgetMore(String n) {
    return '+$n more';
  }

  @override
  String widgetLastTaken(String medicine, String time) {
    return '✔ Good: $medicine taken at $time';
  }

  @override
  String widgetLastMissed(String medicine, String time) {
    return '✖ Missed: $medicine ($time)';
  }

  @override
  String get widgetLogin => 'Open SmartMMS and log in';

  @override
  String get voiceSection => 'Your own voice';

  @override
  String get voiceHelp =>
      'Record a voice (for example \"Khoka, take your morning medicine\") for each part of the day. At that time this phone plays your voice instead of the reminder sound, even when the phone is on silent. The voice stays on this phone only.';

  @override
  String get voiceChannelName => 'Own voice';

  @override
  String get voiceMorning => 'Morning (4 AM – 12 PM)';

  @override
  String get voiceNoon => 'Noon (12 PM – 4 PM)';

  @override
  String get voiceEvening => 'Evening (4 PM – 8 PM)';

  @override
  String get voiceNight => 'Night (8 PM – 4 AM)';

  @override
  String get voiceNone => 'No voice saved – the normal sound plays';

  @override
  String get voiceRecord => 'Record';

  @override
  String get voiceStop => 'Stop and save';

  @override
  String get voiceRecording => 'Recording… speak now (up to 30 seconds)';

  @override
  String get voicePick => 'Choose a file';

  @override
  String get voicePlay => 'Listen';

  @override
  String get voiceStopPlay => 'Stop';

  @override
  String get voiceDelete => 'Delete';

  @override
  String get voiceTest => 'Test as reminder';

  @override
  String get voiceSaved => 'Voice saved.';

  @override
  String get voiceFailed => 'The voice could not be saved. Please try again.';

  @override
  String get voiceNeedMic => 'Allow the microphone to record a voice.';

  @override
  String get voiceOldPhone =>
      'This phone (Android 9 or older) cannot use your own voice as a reminder sound. The normal sound plays.';

  @override
  String get voiceFileName => 'Voice from a file';

  @override
  String get voiceRecordedName => 'Recorded voice';
}
