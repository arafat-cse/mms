import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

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
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SmartMMS'**
  String get appName;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the website. Check the internet connection and the website address.'**
  String get networkError;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied;

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusNever.
  ///
  /// In en, this message translates to:
  /// **'Never connected'**
  String get statusNever;

  /// No description provided for @noCompartment.
  ///
  /// In en, this message translates to:
  /// **'No compartment'**
  String get noCompartment;

  /// No description provided for @compartmentChip.
  ///
  /// In en, this message translates to:
  /// **'Comp. {n}'**
  String compartmentChip(String n);

  /// No description provided for @insulin.
  ///
  /// In en, this message translates to:
  /// **'Insulin'**
  String get insulin;

  /// No description provided for @snoozedTimes.
  ///
  /// In en, this message translates to:
  /// **'Snoozed {n}×'**
  String snoozedTimes(String n);

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String atTime(String time);

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get never;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minutesAgo(String n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String hoursAgo(String n);

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @noDays.
  ///
  /// In en, this message translates to:
  /// **'No days'**
  String get noDays;

  /// No description provided for @mealAny.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get mealAny;

  /// No description provided for @mealBefore.
  ///
  /// In en, this message translates to:
  /// **'Before meal'**
  String get mealBefore;

  /// No description provided for @mealAfter.
  ///
  /// In en, this message translates to:
  /// **'After meal'**
  String get mealAfter;

  /// No description provided for @insulinRapid.
  ///
  /// In en, this message translates to:
  /// **'Rapid-acting'**
  String get insulinRapid;

  /// No description provided for @insulinShort.
  ///
  /// In en, this message translates to:
  /// **'Short-acting'**
  String get insulinShort;

  /// No description provided for @insulinIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get insulinIntermediate;

  /// No description provided for @insulinLong.
  ///
  /// In en, this message translates to:
  /// **'Long-acting'**
  String get insulinLong;

  /// No description provided for @insulinMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get insulinMixed;

  /// No description provided for @diabetesType1.
  ///
  /// In en, this message translates to:
  /// **'Type 1'**
  String get diabetesType1;

  /// No description provided for @diabetesType2.
  ///
  /// In en, this message translates to:
  /// **'Type 2'**
  String get diabetesType2;

  /// No description provided for @diabetesGestational.
  ///
  /// In en, this message translates to:
  /// **'Gestational'**
  String get diabetesGestational;

  /// No description provided for @diabetesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get diabetesOther;

  /// No description provided for @ctxFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get ctxFasting;

  /// No description provided for @ctxBeforeMeal.
  ///
  /// In en, this message translates to:
  /// **'Before meal'**
  String get ctxBeforeMeal;

  /// No description provided for @ctxAfterMeal.
  ///
  /// In en, this message translates to:
  /// **'After meal'**
  String get ctxAfterMeal;

  /// No description provided for @ctxBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get ctxBedtime;

  /// No description provided for @ctxRandom.
  ///
  /// In en, this message translates to:
  /// **'Any other time'**
  String get ctxRandom;

  /// No description provided for @relMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relMother;

  /// No description provided for @relFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relFather;

  /// No description provided for @relSon.
  ///
  /// In en, this message translates to:
  /// **'Son'**
  String get relSon;

  /// No description provided for @relDaughter.
  ///
  /// In en, this message translates to:
  /// **'Daughter'**
  String get relDaughter;

  /// No description provided for @relGrandmother.
  ///
  /// In en, this message translates to:
  /// **'Grandmother'**
  String get relGrandmother;

  /// No description provided for @relGrandfather.
  ///
  /// In en, this message translates to:
  /// **'Grandfather'**
  String get relGrandfather;

  /// No description provided for @relBrother.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get relBrother;

  /// No description provided for @relSister.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get relSister;

  /// No description provided for @relHusband.
  ///
  /// In en, this message translates to:
  /// **'Husband'**
  String get relHusband;

  /// No description provided for @relWife.
  ///
  /// In en, this message translates to:
  /// **'Wife'**
  String get relWife;

  /// No description provided for @relOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relOther;

  /// No description provided for @unitsValue.
  ///
  /// In en, this message translates to:
  /// **'{n} units'**
  String unitsValue(String n);

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @familyLogin.
  ///
  /// In en, this message translates to:
  /// **'Family login'**
  String get familyLogin;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @bangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get bangla;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to your family account'**
  String get loginTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @typeEmail.
  ///
  /// In en, this message translates to:
  /// **'Type your email address.'**
  String get typeEmail;

  /// No description provided for @typePassword.
  ///
  /// In en, this message translates to:
  /// **'Type your password.'**
  String get typePassword;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @websiteAddress.
  ///
  /// In en, this message translates to:
  /// **'Website address'**
  String get websiteAddress;

  /// No description provided for @websiteHelper.
  ///
  /// In en, this message translates to:
  /// **'Test builds only. The real app has the website built in.'**
  String get websiteHelper;

  /// No description provided for @appNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This copy of the app was made without the website address. Please get the app again from the company.'**
  String get appNotConfigured;

  /// No description provided for @typeWebsite.
  ///
  /// In en, this message translates to:
  /// **'Type the website address.'**
  String get typeWebsite;

  /// No description provided for @loginHelp.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Ask the company for one. Forgot your password? The family owner can give you a new one under Family logins, or call support.'**
  String get loginHelp;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loginEnded.
  ///
  /// In en, this message translates to:
  /// **'Your login has ended. Please log in again.'**
  String get loginEnded;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @tempPasswordNotice.
  ///
  /// In en, this message translates to:
  /// **'You are using a temporary password. Choose your own password to continue.'**
  String get tempPasswordNotice;

  /// No description provided for @temporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get temporaryPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get newPasswordHelper;

  /// No description provided for @typeCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Type your current password.'**
  String get typeCurrentPassword;

  /// No description provided for @min8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get min8;

  /// No description provided for @newPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'New password again'**
  String get newPasswordAgain;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The two new passwords are not the same.'**
  String get passwordsDiffer;

  /// No description provided for @saveNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get saveNewPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed.'**
  String get passwordChanged;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get navMedicines;

  /// No description provided for @navMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get navMembers;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @boxes.
  ///
  /// In en, this message translates to:
  /// **'Boxes'**
  String get boxes;

  /// No description provided for @boxesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Online status, settings, test the box'**
  String get boxesSubtitle;

  /// No description provided for @diabetesCare.
  ///
  /// In en, this message translates to:
  /// **'Diabetes care'**
  String get diabetesCare;

  /// No description provided for @diabetesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Glucose log, insulin schedule'**
  String get diabetesSubtitle;

  /// No description provided for @familyLogins.
  ///
  /// In en, this message translates to:
  /// **'Family logins'**
  String get familyLogins;

  /// No description provided for @familyLoginsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Give relatives their own login'**
  String get familyLoginsSubtitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your name and password'**
  String get profileSubtitle;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsOn.
  ///
  /// In en, this message translates to:
  /// **'On: missed doses, temperature, box offline'**
  String get notificationsOn;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Off. Allow notifications for SmartMMS in the phone settings.'**
  String get notificationsDenied;

  /// No description provided for @notificationsNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Not set up in this app version.'**
  String get notificationsNotSetUp;

  /// No description provided for @notificationsTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notificationsTurnOn;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Missed doses, storage temperature and box offline'**
  String get notificationChannelDesc;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutQuestion;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need your email and password to log in again.'**
  String get logOutMessage;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicine;

  /// No description provided for @noProblems.
  ///
  /// In en, this message translates to:
  /// **'No problems right now.'**
  String get noProblems;

  /// No description provided for @addFirstMember.
  ///
  /// In en, this message translates to:
  /// **'Add the first member'**
  String get addFirstMember;

  /// No description provided for @addFirstMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the person who takes the medicines, then give them a box.'**
  String get addFirstMemberMessage;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMember;

  /// No description provided for @diabetic.
  ///
  /// In en, this message translates to:
  /// **'Diabetic'**
  String get diabetic;

  /// No description provided for @noBoxYet.
  ///
  /// In en, this message translates to:
  /// **'No box yet'**
  String get noBoxYet;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String lastSeen(String time);

  /// No description provided for @temperatureAlarm.
  ///
  /// In en, this message translates to:
  /// **'Temperature alarm'**
  String get temperatureAlarm;

  /// No description provided for @clockNotSet.
  ///
  /// In en, this message translates to:
  /// **'Clock not set'**
  String get clockNotSet;

  /// No description provided for @noMedicinesToday.
  ///
  /// In en, this message translates to:
  /// **'No medicines today.'**
  String get noMedicinesToday;

  /// No description provided for @takenCount.
  ///
  /// In en, this message translates to:
  /// **'{taken}/{total} taken'**
  String takenCount(String taken, String total);

  /// No description provided for @noMembersYet.
  ///
  /// In en, this message translates to:
  /// **'No members yet'**
  String get noMembersYet;

  /// No description provided for @noMembersMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the people in your family who take medicines.'**
  String get noMembersMessage;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeMemberTitle(String name);

  /// No description provided for @removeMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes {name}\'s medicines, dose times and history. The box stays with your family and becomes free.'**
  String removeMemberMessage(String name);

  /// No description provided for @memberRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed.'**
  String memberRemoved(String name);

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{n} years'**
  String yearsOld(String n);

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @diabeticType.
  ///
  /// In en, this message translates to:
  /// **'Diabetic {type}'**
  String diabeticType(String type);

  /// No description provided for @boxInfo.
  ///
  /// In en, this message translates to:
  /// **'{serial} · {n} compartments'**
  String boxInfo(String serial, String n);

  /// No description provided for @editMember.
  ///
  /// In en, this message translates to:
  /// **'Edit member'**
  String get editMember;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @typeName.
  ///
  /// In en, this message translates to:
  /// **'Type a name.'**
  String get typeName;

  /// No description provided for @relationOptional.
  ///
  /// In en, this message translates to:
  /// **'Relation (optional)'**
  String get relationOptional;

  /// No description provided for @relationHint.
  ///
  /// In en, this message translates to:
  /// **'Mother, Father, Grandmother…'**
  String get relationHint;

  /// No description provided for @ageOptional.
  ///
  /// In en, this message translates to:
  /// **'Age (optional)'**
  String get ageOptional;

  /// No description provided for @colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @diabeticMember.
  ///
  /// In en, this message translates to:
  /// **'Diabetic member'**
  String get diabeticMember;

  /// No description provided for @diabeticMemberHelp.
  ///
  /// In en, this message translates to:
  /// **'Shows the Diabetes care pages: glucose log and insulin.'**
  String get diabeticMemberHelp;

  /// No description provided for @diabetesTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Diabetes type'**
  String get diabetesTypeLabel;

  /// No description provided for @chooseDiabetesType.
  ///
  /// In en, this message translates to:
  /// **'Choose the diabetes type.'**
  String get chooseDiabetesType;

  /// No description provided for @targetLow.
  ///
  /// In en, this message translates to:
  /// **'Target low (mg/dL)'**
  String get targetLow;

  /// No description provided for @targetHigh.
  ///
  /// In en, this message translates to:
  /// **'Target high (mg/dL)'**
  String get targetHigh;

  /// No description provided for @box.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get box;

  /// No description provided for @noFreeBox.
  ///
  /// In en, this message translates to:
  /// **'Your family has no free box right now.'**
  String get noFreeBox;

  /// No description provided for @noBox.
  ///
  /// In en, this message translates to:
  /// **'No box'**
  String get noBox;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @memberAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} was added.'**
  String memberAdded(String name);

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @addFor.
  ///
  /// In en, this message translates to:
  /// **'Add for {name}'**
  String addFor(String name);

  /// No description provided for @addMemberFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a member first'**
  String get addMemberFirst;

  /// No description provided for @medicinesBelongMessage.
  ///
  /// In en, this message translates to:
  /// **'Medicines belong to a member of your family.'**
  String get medicinesBelongMessage;

  /// No description provided for @noMedicinesFor.
  ///
  /// In en, this message translates to:
  /// **'No medicines for {name} yet'**
  String noMedicinesFor(String name);

  /// No description provided for @switchedOff.
  ///
  /// In en, this message translates to:
  /// **'Switched off'**
  String get switchedOff;

  /// No description provided for @weekAtGlance.
  ///
  /// In en, this message translates to:
  /// **'The week at a glance'**
  String get weekAtGlance;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @testBox.
  ///
  /// In en, this message translates to:
  /// **'Test box'**
  String get testBox;

  /// No description provided for @testSent.
  ///
  /// In en, this message translates to:
  /// **'Test sent. The box beeps and lights each compartment at its next check-in.'**
  String get testSent;

  /// No description provided for @noBoxForMember.
  ///
  /// In en, this message translates to:
  /// **'{name} has no box yet. Give a box on the Members page so it can remind them.'**
  String noBoxForMember(String name);

  /// No description provided for @insulinWithType.
  ///
  /// In en, this message translates to:
  /// **'Insulin {type}'**
  String insulinWithType(String type);

  /// No description provided for @offWord.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get offWord;

  /// No description provided for @onWord.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get onWord;

  /// No description provided for @stepWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get stepWho;

  /// No description provided for @stepMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get stepMedicine;

  /// No description provided for @stepCompartment.
  ///
  /// In en, this message translates to:
  /// **'Compartment'**
  String get stepCompartment;

  /// No description provided for @stepTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get stepTimes;

  /// No description provided for @stepDaysDose.
  ///
  /// In en, this message translates to:
  /// **'Days and dose'**
  String get stepDaysDose;

  /// No description provided for @stepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get stepCheck;

  /// No description provided for @stepTitle.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}: {title}'**
  String stepTitle(String n, String total, String title);

  /// No description provided for @chooseWho.
  ///
  /// In en, this message translates to:
  /// **'Choose who takes this medicine.'**
  String get chooseWho;

  /// No description provided for @typeMedicineName.
  ///
  /// In en, this message translates to:
  /// **'Type the medicine name.'**
  String get typeMedicineName;

  /// No description provided for @chooseInsulinType.
  ///
  /// In en, this message translates to:
  /// **'Choose the insulin type.'**
  String get chooseInsulinType;

  /// No description provided for @chooseCompartment.
  ///
  /// In en, this message translates to:
  /// **'Choose a compartment (or \"No compartment\").'**
  String get chooseCompartment;

  /// No description provided for @addOneTime.
  ///
  /// In en, this message translates to:
  /// **'Add at least one time.'**
  String get addOneTime;

  /// No description provided for @chooseOneDay.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get chooseOneDay;

  /// No description provided for @typeUnits.
  ///
  /// In en, this message translates to:
  /// **'Type the insulin units (0.5 to 300).'**
  String get typeUnits;

  /// No description provided for @typeDose.
  ///
  /// In en, this message translates to:
  /// **'Type the dose, for example \"1 tablet\".'**
  String get typeDose;

  /// No description provided for @endBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be before the start date.'**
  String get endBeforeStart;

  /// No description provided for @medicineSaved.
  ///
  /// In en, this message translates to:
  /// **'Medicine saved'**
  String get medicineSaved;

  /// No description provided for @medicineName.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medicineName;

  /// No description provided for @strengthOptional.
  ///
  /// In en, this message translates to:
  /// **'Strength (optional)'**
  String get strengthOptional;

  /// No description provided for @tabletOrOther.
  ///
  /// In en, this message translates to:
  /// **'Tablet or other'**
  String get tabletOrOther;

  /// No description provided for @insulinTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Insulin type'**
  String get insulinTypeLabel;

  /// No description provided for @whichCompartment.
  ///
  /// In en, this message translates to:
  /// **'Which compartment lights up?'**
  String get whichCompartment;

  /// No description provided for @emptyCompartment.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptyCompartment;

  /// No description provided for @reminderOnly.
  ///
  /// In en, this message translates to:
  /// **'Reminder only, no light'**
  String get reminderOnly;

  /// No description provided for @memberHasNoBox.
  ///
  /// In en, this message translates to:
  /// **'{name} has no box yet'**
  String memberHasNoBox(String name);

  /// No description provided for @compartmentN.
  ///
  /// In en, this message translates to:
  /// **'Compartment {n}'**
  String compartmentN(String n);

  /// No description provided for @whenBeep.
  ///
  /// In en, this message translates to:
  /// **'When should the box beep? One dose time per chip.'**
  String get whenBeep;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @insulinUnits.
  ///
  /// In en, this message translates to:
  /// **'Insulin units'**
  String get insulinUnits;

  /// No description provided for @unitsSuffix.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get unitsSuffix;

  /// No description provided for @noDoseAdvice.
  ///
  /// In en, this message translates to:
  /// **'Type the units from the doctor\'s prescription. SmartMMS does not give dose advice.'**
  String get noDoseAdvice;

  /// No description provided for @dose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get dose;

  /// No description provided for @doseDefault.
  ///
  /// In en, this message translates to:
  /// **'1 tablet'**
  String get doseDefault;

  /// No description provided for @meal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get meal;

  /// No description provided for @startOptional.
  ///
  /// In en, this message translates to:
  /// **'Start (optional)'**
  String get startOptional;

  /// No description provided for @endOptional.
  ///
  /// In en, this message translates to:
  /// **'End (optional)'**
  String get endOptional;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @who.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get who;

  /// No description provided for @kind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get kind;

  /// No description provided for @compartment.
  ///
  /// In en, this message translates to:
  /// **'Compartment'**
  String get compartment;

  /// No description provided for @times.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get times;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// No description provided for @nowWord.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get nowWord;

  /// No description provided for @noEnd.
  ///
  /// In en, this message translates to:
  /// **'no end'**
  String get noEnd;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andWord;

  /// No description provided for @summaryNoBox.
  ///
  /// In en, this message translates to:
  /// **'{name} has no box yet. Once a box is given it will beep at {times}.'**
  String summaryNoBox(String name, String times);

  /// No description provided for @summaryNoSlot.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s box will beep at {times}.'**
  String summaryNoSlot(String name, String times);

  /// No description provided for @summarySlot.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s box will beep at {times} and light compartment {slot}.'**
  String summarySlot(String name, String times, String slot);

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @noon.
  ///
  /// In en, this message translates to:
  /// **'Noon'**
  String get noon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @night.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get night;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get chooseTime;

  /// No description provided for @otherTime.
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get otherTime;

  /// No description provided for @noTimeYet.
  ///
  /// In en, this message translates to:
  /// **'No time chosen yet.'**
  String get noTimeYet;

  /// No description provided for @editMedicine.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine'**
  String get editMedicine;

  /// No description provided for @medicineOffNotice.
  ///
  /// In en, this message translates to:
  /// **'This medicine is switched off. The box does not remind for it.'**
  String get medicineOffNotice;

  /// No description provided for @switchOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch off {name}?'**
  String switchOffTitle(String name);

  /// No description provided for @switchOffMessage.
  ///
  /// In en, this message translates to:
  /// **'The box stops reminding. The history stays. You can switch it on again later.'**
  String get switchOffMessage;

  /// No description provided for @switchOff.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get switchOff;

  /// No description provided for @switchOn.
  ///
  /// In en, this message translates to:
  /// **'Switch on'**
  String get switchOn;

  /// No description provided for @switchedOffMsg.
  ///
  /// In en, this message translates to:
  /// **'{name} was switched off.'**
  String switchedOffMsg(String name);

  /// No description provided for @switchedOnMsg.
  ///
  /// In en, this message translates to:
  /// **'{name} was switched on.'**
  String switchedOnMsg(String name);

  /// No description provided for @deleteMedicineTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteMedicineTitle(String name);

  /// No description provided for @deleteMedicineMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes the medicine, its dose times AND its history. To keep the history, use \"Switch off\" instead.'**
  String get deleteMedicineMessage;

  /// No description provided for @deletedMsg.
  ///
  /// In en, this message translates to:
  /// **'{name} was deleted.'**
  String deletedMsg(String name);

  /// No description provided for @deleteTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the {time} dose time?'**
  String deleteTimeTitle(String time);

  /// No description provided for @deleteTimeMessage.
  ///
  /// In en, this message translates to:
  /// **'Its history is deleted too. To keep it, switch the time off instead.'**
  String get deleteTimeMessage;

  /// No description provided for @doseTimes.
  ///
  /// In en, this message translates to:
  /// **'Dose times'**
  String get doseTimes;

  /// No description provided for @addTimes.
  ///
  /// In en, this message translates to:
  /// **'Add times'**
  String get addTimes;

  /// No description provided for @noDoseTimes.
  ///
  /// In en, this message translates to:
  /// **'No dose times yet.'**
  String get noDoseTimes;

  /// No description provided for @stopMedicine.
  ///
  /// In en, this message translates to:
  /// **'Stop this medicine'**
  String get stopMedicine;

  /// No description provided for @stopMedicineHelp.
  ///
  /// In en, this message translates to:
  /// **'Switch off keeps the history. Delete removes the medicine and its history for good.'**
  String get stopMedicineHelp;

  /// No description provided for @switchOnAgain.
  ///
  /// In en, this message translates to:
  /// **'Switch on again'**
  String get switchOnAgain;

  /// No description provided for @addDoseTimes.
  ///
  /// In en, this message translates to:
  /// **'Add dose times'**
  String get addDoseTimes;

  /// No description provided for @editDoseTime.
  ///
  /// In en, this message translates to:
  /// **'Edit dose time'**
  String get editDoseTime;

  /// No description provided for @doseTimeRemoved.
  ///
  /// In en, this message translates to:
  /// **'This dose time was removed.'**
  String get doseTimeRemoved;

  /// No description provided for @chooseATime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time.'**
  String get chooseATime;

  /// No description provided for @typeTheUnits.
  ///
  /// In en, this message translates to:
  /// **'Type the insulin units.'**
  String get typeTheUnits;

  /// No description provided for @typeTheDose.
  ///
  /// In en, this message translates to:
  /// **'Type the dose.'**
  String get typeTheDose;

  /// No description provided for @doseTimesSaved.
  ///
  /// In en, this message translates to:
  /// **'Dose times saved.'**
  String get doseTimesSaved;

  /// No description provided for @noBoxMessage.
  ///
  /// In en, this message translates to:
  /// **'The company gives your family its boxes. Call support if you are waiting for one.'**
  String get noBoxMessage;

  /// No description provided for @giveBoxTo.
  ///
  /// In en, this message translates to:
  /// **'Give this box to'**
  String get giveBoxTo;

  /// No description provided for @givenTo.
  ///
  /// In en, this message translates to:
  /// **'The box was given to {name}.'**
  String givenTo(String name);

  /// No description provided for @takeAwayTitle.
  ///
  /// In en, this message translates to:
  /// **'Take the box away from {name}?'**
  String takeAwayTitle(String name);

  /// No description provided for @takeAwayMessage.
  ///
  /// In en, this message translates to:
  /// **'The box stops reminding {name}. It stays with your family and can be given to someone else.'**
  String takeAwayMessage(String name);

  /// No description provided for @takeAway.
  ///
  /// In en, this message translates to:
  /// **'Take away'**
  String get takeAway;

  /// No description provided for @boxFree.
  ///
  /// In en, this message translates to:
  /// **'The box is free now.'**
  String get boxFree;

  /// No description provided for @notGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given to anyone yet'**
  String get notGiven;

  /// No description provided for @compartments.
  ///
  /// In en, this message translates to:
  /// **'Compartments'**
  String get compartments;

  /// No description provided for @lastSeenLabel.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeenLabel;

  /// No description provided for @wifiSignal.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi signal'**
  String get wifiSignal;

  /// No description provided for @firmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get firmware;

  /// No description provided for @clock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get clock;

  /// No description provided for @clockCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get clockCorrect;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @safeRange.
  ///
  /// In en, this message translates to:
  /// **'safe {min}–{max} °C'**
  String safeRange(String min, String max);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsSummary.
  ///
  /// In en, this message translates to:
  /// **'Snooze {snooze} min · missed after {missed} min · buzzer {buzzer} · check-in every {sync} s'**
  String settingsSummary(
    String snooze,
    String missed,
    String buzzer,
    String sync,
  );

  /// No description provided for @testWaiting.
  ///
  /// In en, this message translates to:
  /// **'Test is waiting for the box. It runs at the box\'s next check-in.'**
  String get testWaiting;

  /// No description provided for @giveTo.
  ///
  /// In en, this message translates to:
  /// **'Give to…'**
  String get giveTo;

  /// No description provided for @takeAwayFrom.
  ///
  /// In en, this message translates to:
  /// **'Take away from {name}'**
  String takeAwayFrom(String name);

  /// No description provided for @guideWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get guideWifi;

  /// No description provided for @guideWifiText.
  ///
  /// In en, this message translates to:
  /// **'We set up the Wi-Fi for you. Plug the box in at home and wait until it shows Online here (about a minute). If it stays offline, check that the home Wi-Fi works, then call support.'**
  String get guideWifiText;

  /// No description provided for @guideButtons.
  ///
  /// In en, this message translates to:
  /// **'The two buttons'**
  String get guideButtons;

  /// No description provided for @guideConfirm.
  ///
  /// In en, this message translates to:
  /// **'• Confirm: the medicine was taken. The light goes off and the green light shows.'**
  String get guideConfirm;

  /// No description provided for @guideSnooze.
  ///
  /// In en, this message translates to:
  /// **'• Snooze: remind again a little later.'**
  String get guideSnooze;

  /// No description provided for @guideReset.
  ///
  /// In en, this message translates to:
  /// **'• Hold both buttons for 15 seconds: factory reset (only when support asks).'**
  String get guideReset;

  /// No description provided for @guideLights.
  ///
  /// In en, this message translates to:
  /// **'What the lights mean'**
  String get guideLights;

  /// No description provided for @guideLight1.
  ///
  /// In en, this message translates to:
  /// **'• Yellow light at a compartment: take the medicine from THIS compartment now.'**
  String get guideLight1;

  /// No description provided for @guideLight2.
  ///
  /// In en, this message translates to:
  /// **'• Yellow fast blink: insulin time.'**
  String get guideLight2;

  /// No description provided for @guideLight3.
  ///
  /// In en, this message translates to:
  /// **'• Yellow slow blink: snoozed.'**
  String get guideLight3;

  /// No description provided for @guideLight4.
  ///
  /// In en, this message translates to:
  /// **'• Green: taken, thank you.'**
  String get guideLight4;

  /// No description provided for @guideLight5.
  ///
  /// In en, this message translates to:
  /// **'• Red: a dose was missed.'**
  String get guideLight5;

  /// No description provided for @guideLight6.
  ///
  /// In en, this message translates to:
  /// **'• Red double blink: the storage temperature is outside the safe range.'**
  String get guideLight6;

  /// No description provided for @guideLight7.
  ///
  /// In en, this message translates to:
  /// **'• Blue light blinking on the board: the box is offline (reminders still work).'**
  String get guideLight7;

  /// No description provided for @boxSettings.
  ///
  /// In en, this message translates to:
  /// **'Box settings'**
  String get boxSettings;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// No description provided for @currentOffset.
  ///
  /// In en, this message translates to:
  /// **'Current (UTC offset {n} min)'**
  String currentOffset(String n);

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @snoozeHelp.
  ///
  /// In en, this message translates to:
  /// **'1 to 30 minutes.'**
  String get snoozeHelp;

  /// No description provided for @missedAfter.
  ///
  /// In en, this message translates to:
  /// **'Missed after'**
  String get missedAfter;

  /// No description provided for @missedHelp.
  ///
  /// In en, this message translates to:
  /// **'5 to 240 minutes, longer than the snooze.'**
  String get missedHelp;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in every'**
  String get checkIn;

  /// No description provided for @checkInHelp.
  ///
  /// In en, this message translates to:
  /// **'15 to 600 seconds.'**
  String get checkInHelp;

  /// No description provided for @buzzer.
  ///
  /// In en, this message translates to:
  /// **'Buzzer'**
  String get buzzer;

  /// No description provided for @buzzerHelp.
  ///
  /// In en, this message translates to:
  /// **'Beep when it is time. Off = lights only.'**
  String get buzzerHelp;

  /// No description provided for @watchTemp.
  ///
  /// In en, this message translates to:
  /// **'Watch the storage temperature'**
  String get watchTemp;

  /// No description provided for @watchTempHelp.
  ///
  /// In en, this message translates to:
  /// **'Insulin is usually kept between 2 and 8 °C. Follow the medicine leaflet.'**
  String get watchTempHelp;

  /// No description provided for @lowestSafe.
  ///
  /// In en, this message translates to:
  /// **'Lowest safe'**
  String get lowestSafe;

  /// No description provided for @highestSafe.
  ///
  /// In en, this message translates to:
  /// **'Highest safe'**
  String get highestSafe;

  /// No description provided for @compartmentNames.
  ///
  /// In en, this message translates to:
  /// **'Compartment names'**
  String get compartmentNames;

  /// No description provided for @compartmentNamesHelp.
  ///
  /// In en, this message translates to:
  /// **'Only for people. The box lights the compartment by its number.'**
  String get compartmentNamesHelp;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get saveSettings;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved. The box reads them at its next check-in.'**
  String get settingsSaved;

  /// No description provided for @downloadCsv.
  ///
  /// In en, this message translates to:
  /// **'Download CSV'**
  String get downloadCsv;

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @everyStatus.
  ///
  /// In en, this message translates to:
  /// **'Every status'**
  String get everyStatus;

  /// No description provided for @statusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get statusTaken;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @statusSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed'**
  String get statusSnoozed;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @waitingSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Waiting / snoozed'**
  String get waitingSnoozed;

  /// No description provided for @takenOnTime.
  ///
  /// In en, this message translates to:
  /// **'Taken on time'**
  String get takenOnTime;

  /// No description provided for @noDosesPeriod.
  ///
  /// In en, this message translates to:
  /// **'No doses in this period'**
  String get noDosesPeriod;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPage;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String pageOf(String n, String total);

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'SmartMMS is a reminder and logging tool. It does not calculate or recommend insulin doses and is not a medical device. Follow your doctor\'s prescription.'**
  String get disclaimer;

  /// No description provided for @noDiabeticMember.
  ///
  /// In en, this message translates to:
  /// **'No diabetic member'**
  String get noDiabeticMember;

  /// No description provided for @noDiabeticMessage.
  ///
  /// In en, this message translates to:
  /// **'Mark a member as \"Diabetic member\" on the Members page to use these pages.'**
  String get noDiabeticMessage;

  /// No description provided for @noReadingYet.
  ///
  /// In en, this message translates to:
  /// **'No glucose reading yet'**
  String get noReadingYet;

  /// No description provided for @latestValue.
  ///
  /// In en, this message translates to:
  /// **'Latest {value} mg/dL · {date} {time}'**
  String latestValue(String value, String date, String time);

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @glucoseLog.
  ///
  /// In en, this message translates to:
  /// **'Glucose log'**
  String get glucoseLog;

  /// No description provided for @glucoseFab.
  ///
  /// In en, this message translates to:
  /// **'Glucose'**
  String get glucoseFab;

  /// No description provided for @latestGlucose.
  ///
  /// In en, this message translates to:
  /// **'Latest glucose'**
  String get latestGlucose;

  /// No description provided for @noReadingAddFirst.
  ///
  /// In en, this message translates to:
  /// **'No reading yet. Tap \"+ Glucose\" to add the first one.'**
  String get noReadingAddFirst;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target {low}–{high} mg/dL'**
  String target(String low, String high);

  /// No description provided for @todayInsulin.
  ///
  /// In en, this message translates to:
  /// **'Today: insulin'**
  String get todayInsulin;

  /// No description provided for @noInsulinToday.
  ///
  /// In en, this message translates to:
  /// **'No insulin today.'**
  String get noInsulinToday;

  /// No description provided for @todayOther.
  ///
  /// In en, this message translates to:
  /// **'Today: tablets and other'**
  String get todayOther;

  /// No description provided for @noOtherToday.
  ///
  /// In en, this message translates to:
  /// **'No other medicines today.'**
  String get noOtherToday;

  /// No description provided for @insulinStorage.
  ///
  /// In en, this message translates to:
  /// **'Insulin storage'**
  String get insulinStorage;

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowLabel;

  /// No description provided for @safeRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Safe range'**
  String get safeRangeLabel;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @lastNDays.
  ///
  /// In en, this message translates to:
  /// **'last {n} days'**
  String lastNDays(String n);

  /// No description provided for @inRange.
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get inRange;

  /// No description provided for @readings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get readings;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @lowestHighest.
  ///
  /// In en, this message translates to:
  /// **'Lowest–highest'**
  String get lowestHighest;

  /// No description provided for @inRangeExplain.
  ///
  /// In en, this message translates to:
  /// **'\"In range\" = share of readings between the member\'s targets.'**
  String get inRangeExplain;

  /// No description provided for @deleteReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this reading?'**
  String get deleteReadingTitle;

  /// No description provided for @daysN.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String daysN(String n);

  /// No description provided for @glucoseChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Glucose (mg/dL)'**
  String get glucoseChartTitle;

  /// No description provided for @noReadingsPeriod.
  ///
  /// In en, this message translates to:
  /// **'No readings in this period.'**
  String get noReadingsPeriod;

  /// No description provided for @byName.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String byName(String name);

  /// No description provided for @addInsulin.
  ///
  /// In en, this message translates to:
  /// **'Add insulin'**
  String get addInsulin;

  /// No description provided for @noInsulinYet.
  ///
  /// In en, this message translates to:
  /// **'No insulin yet'**
  String get noInsulinYet;

  /// No description provided for @diabetesCareOf.
  ///
  /// In en, this message translates to:
  /// **'Diabetes care · {name}'**
  String diabetesCareOf(String name);

  /// No description provided for @addReading.
  ///
  /// In en, this message translates to:
  /// **'Add glucose reading'**
  String get addReading;

  /// No description provided for @editReading.
  ///
  /// In en, this message translates to:
  /// **'Edit glucose reading'**
  String get editReading;

  /// No description provided for @typeGlucose.
  ///
  /// In en, this message translates to:
  /// **'Type the glucose value in mg/dL.'**
  String get typeGlucose;

  /// No description provided for @glucose.
  ///
  /// In en, this message translates to:
  /// **'Glucose'**
  String get glucose;

  /// No description provided for @whenMeasured.
  ///
  /// In en, this message translates to:
  /// **'When measured'**
  String get whenMeasured;

  /// No description provided for @dateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get dateTime;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @saveReading.
  ///
  /// In en, this message translates to:
  /// **'Save reading'**
  String get saveReading;

  /// No description provided for @readingSaved.
  ///
  /// In en, this message translates to:
  /// **'{value} mg/dL saved.'**
  String readingSaved(String value);

  /// No description provided for @loginsNotice.
  ///
  /// In en, this message translates to:
  /// **'Give each relative their own login. They can see and change medicines, but only you can manage logins, remove members and take boxes away.'**
  String get loginsNotice;

  /// No description provided for @addLogin.
  ///
  /// In en, this message translates to:
  /// **'Add a login'**
  String get addLogin;

  /// No description provided for @loginCreated.
  ///
  /// In en, this message translates to:
  /// **'Login created'**
  String get loginCreated;

  /// No description provided for @newTempPassword.
  ///
  /// In en, this message translates to:
  /// **'New temporary password'**
  String get newTempPassword;

  /// No description provided for @shownOnce.
  ///
  /// In en, this message translates to:
  /// **'This password is shown only once. Send it now.'**
  String get shownOnce;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get copyMessage;

  /// No description provided for @loginOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get loginOn;

  /// No description provided for @switchOffLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch off {name}\'s login?'**
  String switchOffLoginTitle(String name);

  /// No description provided for @switchOffLoginMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is logged out at once, on the website and in the app.'**
  String switchOffLoginMessage(String name);

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'New temporary password for {name}?'**
  String resetTitle(String name);

  /// No description provided for @resetMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is logged out and must choose a new password at the next login.'**
  String resetMessage(String name);

  /// No description provided for @makeNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Make new password'**
  String get makeNewPassword;

  /// No description provided for @tempPasswordOptional.
  ///
  /// In en, this message translates to:
  /// **'Temporary password (optional)'**
  String get tempPasswordOptional;

  /// No description provided for @tempPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty and one is made for you.'**
  String get tempPasswordHelper;

  /// No description provided for @createLogin.
  ///
  /// In en, this message translates to:
  /// **'Create login'**
  String get createLogin;

  /// No description provided for @scanPrescription.
  ///
  /// In en, this message translates to:
  /// **'Scan a prescription'**
  String get scanPrescription;

  /// No description provided for @typeItIn.
  ///
  /// In en, this message translates to:
  /// **'Type it in'**
  String get typeItIn;

  /// No description provided for @addMedicineHow.
  ///
  /// In en, this message translates to:
  /// **'How do you want to add?'**
  String get addMedicineHow;

  /// No description provided for @scanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo. The app reads the medicines, you check them.'**
  String get scanSubtitle;

  /// No description provided for @typeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step by step, one medicine at a time.'**
  String get typeSubtitle;

  /// No description provided for @scanWhose.
  ///
  /// In en, this message translates to:
  /// **'Whose prescription is it?'**
  String get scanWhose;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoTips.
  ///
  /// In en, this message translates to:
  /// **'Lay the prescription flat in good light, with the whole page in the photo.'**
  String get photoTips;

  /// No description provided for @readingPrescription.
  ///
  /// In en, this message translates to:
  /// **'Reading the prescription…'**
  String get readingPrescription;

  /// No description provided for @readingTakesTime.
  ///
  /// In en, this message translates to:
  /// **'This can take up to a minute.'**
  String get readingTakesTime;

  /// No description provided for @scanConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before the first scan'**
  String get scanConsentTitle;

  /// No description provided for @scanConsentText.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent to the SmartMMS website and read by an AI service (Claude, by Anthropic). The photo is not stored. Nothing is added until you check it.'**
  String get scanConsentText;

  /// No description provided for @iUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get iUnderstand;

  /// No description provided for @checkTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the medicines'**
  String get checkTitle;

  /// No description provided for @checkEvery.
  ///
  /// In en, this message translates to:
  /// **'Check every medicine against the prescription before adding. SmartMMS can misread handwriting.'**
  String get checkEvery;

  /// No description provided for @prescriptionSays.
  ///
  /// In en, this message translates to:
  /// **'Prescription says: {text}'**
  String prescriptionSays(String text);

  /// No description provided for @checkThis.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get checkThis;

  /// No description provided for @noMedicinesFound.
  ///
  /// In en, this message translates to:
  /// **'No medicines found. Add them by hand while looking at the photo.'**
  String get noMedicinesFound;

  /// No description provided for @addByHand.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine by hand'**
  String get addByHand;

  /// No description provided for @timesOfDay.
  ///
  /// In en, this message translates to:
  /// **'Clock times'**
  String get timesOfDay;

  /// No description provided for @compartmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Compartment for each time'**
  String get compartmentsTitle;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @unitTablet.
  ///
  /// In en, this message translates to:
  /// **'tablet'**
  String get unitTablet;

  /// No description provided for @unitCapsule.
  ///
  /// In en, this message translates to:
  /// **'capsule'**
  String get unitCapsule;

  /// No description provided for @unitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitTeaspoon.
  ///
  /// In en, this message translates to:
  /// **'teaspoon'**
  String get unitTeaspoon;

  /// No description provided for @unitUnits.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get unitUnits;

  /// No description provided for @unitDrops.
  ///
  /// In en, this message translates to:
  /// **'drops'**
  String get unitDrops;

  /// No description provided for @unitPuffs.
  ///
  /// In en, this message translates to:
  /// **'puffs'**
  String get unitPuffs;

  /// No description provided for @unitSachet.
  ///
  /// In en, this message translates to:
  /// **'sachet'**
  String get unitSachet;

  /// No description provided for @unitOther.
  ///
  /// In en, this message translates to:
  /// **'dose'**
  String get unitOther;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'How many days'**
  String get durationDays;

  /// No description provided for @ongoingLabel.
  ///
  /// In en, this message translates to:
  /// **'Ongoing (চলবে)'**
  String get ongoingLabel;

  /// No description provided for @insulinUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get insulinUnknown;

  /// No description provided for @addNMedicines.
  ///
  /// In en, this message translates to:
  /// **'Add {n} medicines'**
  String addNMedicines(String n);

  /// No description provided for @addingMedicines.
  ///
  /// In en, this message translates to:
  /// **'Adding medicines…'**
  String get addingMedicines;

  /// No description provided for @addedResult.
  ///
  /// In en, this message translates to:
  /// **'Added: {n}'**
  String addedResult(String n);

  /// No description provided for @notAddedResult.
  ///
  /// In en, this message translates to:
  /// **'Not added:'**
  String get notAddedResult;

  /// No description provided for @nothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one medicine.'**
  String get nothingSelected;

  /// No description provided for @typeNameForAll.
  ///
  /// In en, this message translates to:
  /// **'Type the name of every chosen medicine.'**
  String get typeNameForAll;

  /// No description provided for @chooseTimeFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: choose at least one time of day.'**
  String chooseTimeFor(String name);

  /// No description provided for @typeAmountFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: type the amount for every chosen time.'**
  String typeAmountFor(String name);

  /// No description provided for @insulinUnitsFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: insulin amounts must be numbers of units.'**
  String insulinUnitsFor(String name);

  /// No description provided for @chooseInsulinFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: choose the insulin type.'**
  String chooseInsulinFor(String name);

  /// No description provided for @tapToZoom.
  ///
  /// In en, this message translates to:
  /// **'Tap the photo to zoom'**
  String get tapToZoom;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take another photo'**
  String get retakePhoto;

  /// No description provided for @isInsulin.
  ///
  /// In en, this message translates to:
  /// **'This is insulin'**
  String get isInsulin;

  /// No description provided for @startsToday.
  ///
  /// In en, this message translates to:
  /// **'Starts today. With days written, it ends by itself.'**
  String get startsToday;

  /// No description provided for @memberLogin.
  ///
  /// In en, this message translates to:
  /// **'Member login'**
  String get memberLogin;

  /// No description provided for @loginFor.
  ///
  /// In en, this message translates to:
  /// **'This login is for'**
  String get loginFor;

  /// No description provided for @wholeFamily.
  ///
  /// In en, this message translates to:
  /// **'The whole family'**
  String get wholeFamily;

  /// No description provided for @onlyOneMember.
  ///
  /// In en, this message translates to:
  /// **'Only {name} (sees and manages only their own medicines)'**
  String onlyOneMember(String name);

  /// No description provided for @loginForMemberHelp.
  ///
  /// In en, this message translates to:
  /// **'A member login sees and manages only that member. It cannot see other members or add logins.'**
  String get loginForMemberHelp;

  /// No description provided for @forMember.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String forMember(String name);

  /// No description provided for @giveOwnLoginThisPerson.
  ///
  /// In en, this message translates to:
  /// **'Give this person their own login'**
  String get giveOwnLoginThisPerson;

  /// No description provided for @ownLoginHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. With their own email and password they see and manage only their own medicines, not the rest of the family.'**
  String get ownLoginHelp;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Their email'**
  String get loginEmailLabel;

  /// No description provided for @loginTempPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Temporary password (optional)'**
  String get loginTempPasswordLabel;

  /// No description provided for @loginTempPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty and one is made for you. They choose their own at the first login.'**
  String get loginTempPasswordHelp;

  /// No description provided for @hasOwnLogin.
  ///
  /// In en, this message translates to:
  /// **'Own login: {email} ({state})'**
  String hasOwnLogin(String email, String state);

  /// No description provided for @hasOwnLoginManage.
  ///
  /// In en, this message translates to:
  /// **'Manage it under More → Family logins.'**
  String get hasOwnLoginManage;

  /// No description provided for @memberAddedWithLogin.
  ///
  /// In en, this message translates to:
  /// **'{name} was added with their own login.'**
  String memberAddedWithLogin(String name);

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @saveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get saveName;

  /// No description provided for @nameSaved.
  ///
  /// In en, this message translates to:
  /// **'Your name was saved.'**
  String get nameSaved;

  /// No description provided for @familyLabel.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyLabel;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @changeEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'To change your email, ask the family owner or the company.'**
  String get changeEmailHelp;

  /// No description provided for @doseActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get doseActionTaken;

  /// No description provided for @doseActionMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get doseActionMissed;

  /// No description provided for @doseTakenLate.
  ///
  /// In en, this message translates to:
  /// **'Taken late'**
  String get doseTakenLate;

  /// No description provided for @doseMarkedTaken.
  ///
  /// In en, this message translates to:
  /// **'Marked as taken. Good job!'**
  String get doseMarkedTaken;

  /// No description provided for @doseMarkedMissed.
  ///
  /// In en, this message translates to:
  /// **'Marked as missed.'**
  String get doseMarkedMissed;

  /// No description provided for @doseActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Open SmartMMS and try again.'**
  String get doseActionFailed;

  /// No description provided for @doseChannelName.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminders'**
  String get doseChannelName;

  /// No description provided for @doseChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'A reminder when it is time to take a medicine'**
  String get doseChannelDesc;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminders'**
  String get reminders;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sound, test and home screen widget'**
  String get remindersSubtitle;

  /// No description provided for @reminderEnable.
  ///
  /// In en, this message translates to:
  /// **'Remind me when it is time'**
  String get reminderEnable;

  /// No description provided for @reminderEnableHelp.
  ///
  /// In en, this message translates to:
  /// **'A notification with Taken and Missed buttons appears when a dose is due.'**
  String get reminderEnableHelp;

  /// No description provided for @reminderSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get reminderSound;

  /// No description provided for @reminderSoundHelp.
  ///
  /// In en, this message translates to:
  /// **'Play a sound with the reminder'**
  String get reminderSoundHelp;

  /// No description provided for @reminderVibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get reminderVibrate;

  /// No description provided for @reminderSoundChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the sound'**
  String get reminderSoundChoose;

  /// No description provided for @soundDefault.
  ///
  /// In en, this message translates to:
  /// **'Phone default'**
  String get soundDefault;

  /// No description provided for @soundAlarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm (loud)'**
  String get soundAlarm;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundChime;

  /// No description provided for @soundBell.
  ///
  /// In en, this message translates to:
  /// **'Bell'**
  String get soundBell;

  /// No description provided for @soundBeep.
  ///
  /// In en, this message translates to:
  /// **'Beep'**
  String get soundBeep;

  /// No description provided for @reminderTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get reminderTest;

  /// No description provided for @reminderTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test reminder'**
  String get reminderTestTitle;

  /// No description provided for @reminderTestBody.
  ///
  /// In en, this message translates to:
  /// **'This is how your medicine reminder looks and sounds.'**
  String get reminderTestBody;

  /// No description provided for @reminderBoxNote.
  ///
  /// In en, this message translates to:
  /// **'The box and this phone control the same doses. Press Taken here and the box stops buzzing at its next check-in (about a minute). Press the box button and this phone updates too.'**
  String get reminderBoxNote;

  /// No description provided for @widgetSection.
  ///
  /// In en, this message translates to:
  /// **'Home screen widget'**
  String get widgetSection;

  /// No description provided for @widgetHelp.
  ///
  /// In en, this message translates to:
  /// **'Shows the medicine that is due, with Taken and Missed buttons. You can also add it yourself: long-press the home screen, then Widgets, then SmartMMS.'**
  String get widgetHelp;

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get widgetAdd;

  /// No description provided for @widgetAddManual.
  ///
  /// In en, this message translates to:
  /// **'Your phone cannot add it from here. Long-press the home screen, then Widgets, then SmartMMS.'**
  String get widgetAddManual;

  /// No description provided for @widgetNone.
  ///
  /// In en, this message translates to:
  /// **'No medicine due now'**
  String get widgetNone;

  /// No description provided for @widgetDue.
  ///
  /// In en, this message translates to:
  /// **'Time for medicine'**
  String get widgetDue;

  /// No description provided for @widgetNext.
  ///
  /// In en, this message translates to:
  /// **'Next medicine'**
  String get widgetNext;

  /// No description provided for @widgetAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get widgetAllDone;

  /// No description provided for @widgetGood.
  ///
  /// In en, this message translates to:
  /// **'Good! Everything was taken.'**
  String get widgetGood;

  /// No description provided for @widgetSomeMissed.
  ///
  /// In en, this message translates to:
  /// **'{n} missed today'**
  String widgetSomeMissed(String n);

  /// No description provided for @widgetMore.
  ///
  /// In en, this message translates to:
  /// **'+{n} more'**
  String widgetMore(String n);

  /// No description provided for @widgetLastTaken.
  ///
  /// In en, this message translates to:
  /// **'✔ Good: {medicine} taken at {time}'**
  String widgetLastTaken(String medicine, String time);

  /// No description provided for @widgetLastMissed.
  ///
  /// In en, this message translates to:
  /// **'✖ Missed: {medicine} ({time})'**
  String widgetLastMissed(String medicine, String time);

  /// No description provided for @widgetLogin.
  ///
  /// In en, this message translates to:
  /// **'Open SmartMMS and log in'**
  String get widgetLogin;

  /// No description provided for @voiceSection.
  ///
  /// In en, this message translates to:
  /// **'Your own voice'**
  String get voiceSection;

  /// No description provided for @voiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Record a voice (for example \"Khoka, take your morning medicine\") for each part of the day. At that time this phone plays your voice instead of the reminder sound, even when the phone is on silent. The voice stays on this phone only.'**
  String get voiceHelp;

  /// No description provided for @voiceChannelName.
  ///
  /// In en, this message translates to:
  /// **'Own voice'**
  String get voiceChannelName;

  /// No description provided for @voiceMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning (4 AM – 12 PM)'**
  String get voiceMorning;

  /// No description provided for @voiceNoon.
  ///
  /// In en, this message translates to:
  /// **'Noon (12 PM – 4 PM)'**
  String get voiceNoon;

  /// No description provided for @voiceEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening (4 PM – 8 PM)'**
  String get voiceEvening;

  /// No description provided for @voiceNight.
  ///
  /// In en, this message translates to:
  /// **'Night (8 PM – 4 AM)'**
  String get voiceNight;

  /// No description provided for @voiceNone.
  ///
  /// In en, this message translates to:
  /// **'No voice saved – the normal sound plays'**
  String get voiceNone;

  /// No description provided for @voiceRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get voiceRecord;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and save'**
  String get voiceStop;

  /// No description provided for @voiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording… speak now (up to 30 seconds)'**
  String get voiceRecording;

  /// No description provided for @voicePick.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get voicePick;

  /// No description provided for @voicePlay.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get voicePlay;

  /// No description provided for @voiceStopPlay.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voiceStopPlay;

  /// No description provided for @voiceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get voiceDelete;

  /// No description provided for @voiceTest.
  ///
  /// In en, this message translates to:
  /// **'Test as reminder'**
  String get voiceTest;

  /// No description provided for @voiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Voice saved.'**
  String get voiceSaved;

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice could not be saved. Please try again.'**
  String get voiceFailed;

  /// No description provided for @voiceNeedMic.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to record a voice.'**
  String get voiceNeedMic;

  /// No description provided for @voiceOldPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone (Android 9 or older) cannot use your own voice as a reminder sound. The normal sound plays.'**
  String get voiceOldPhone;

  /// No description provided for @voiceFileName.
  ///
  /// In en, this message translates to:
  /// **'Voice from a file'**
  String get voiceFileName;

  /// No description provided for @voiceRecordedName.
  ///
  /// In en, this message translates to:
  /// **'Recorded voice'**
  String get voiceRecordedName;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
