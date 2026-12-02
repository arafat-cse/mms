// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'SmartMMS';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'সেভ করুন';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get delete => 'মুছে ফেলুন';

  @override
  String get edit => 'বদলান';

  @override
  String get remove => 'সরিয়ে দিন';

  @override
  String get done => 'হয়েছে';

  @override
  String get next => 'পরের ধাপ';

  @override
  String get back => 'আগের ধাপ';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get networkError =>
      'ওয়েবসাইটে পৌঁছানো যায়নি। ইন্টারনেট সংযোগ আর ওয়েবসাইটের ঠিকানা দেখুন।';

  @override
  String get copied => 'কপি হয়েছে।';

  @override
  String get statusOnline => 'অনলাইন';

  @override
  String get statusOffline => 'অফলাইন';

  @override
  String get statusNever => 'কখনো সংযোগ হয়নি';

  @override
  String get noCompartment => 'কোনো খোপ নয়';

  @override
  String compartmentChip(String n) {
    return 'খোপ $n';
  }

  @override
  String get insulin => 'ইনসুলিন';

  @override
  String snoozedTimes(String n) {
    return 'স্নুজ $n বার';
  }

  @override
  String atTime(String time) {
    return '$time-এ';
  }

  @override
  String get never => 'কখনো না';

  @override
  String get justNow => 'এইমাত্র';

  @override
  String minutesAgo(String n) {
    return '$n মিনিট আগে';
  }

  @override
  String hoursAgo(String n) {
    return '$n ঘণ্টা আগে';
  }

  @override
  String get daySun => 'রবি';

  @override
  String get dayMon => 'সোম';

  @override
  String get dayTue => 'মঙ্গল';

  @override
  String get dayWed => 'বুধ';

  @override
  String get dayThu => 'বৃহঃ';

  @override
  String get dayFri => 'শুক্র';

  @override
  String get daySat => 'শনি';

  @override
  String get everyDay => 'প্রতিদিন';

  @override
  String get noDays => 'কোনো দিন নয়';

  @override
  String get mealAny => 'যেকোনো সময়';

  @override
  String get mealBefore => 'খাবারের আগে';

  @override
  String get mealAfter => 'খাবারের পরে';

  @override
  String get insulinRapid => 'দ্রুত-কার্যকর';

  @override
  String get insulinShort => 'স্বল্প-কার্যকর';

  @override
  String get insulinIntermediate => 'মাঝারি';

  @override
  String get insulinLong => 'দীর্ঘ-কার্যকর';

  @override
  String get insulinMixed => 'মিশ্র';

  @override
  String get diabetesType1 => 'টাইপ ১';

  @override
  String get diabetesType2 => 'টাইপ ২';

  @override
  String get diabetesGestational => 'গর্ভকালীন';

  @override
  String get diabetesOther => 'অন্যান্য';

  @override
  String get ctxFasting => 'খালি পেটে';

  @override
  String get ctxBeforeMeal => 'খাবারের আগে';

  @override
  String get ctxAfterMeal => 'খাবারের পরে';

  @override
  String get ctxBedtime => 'ঘুমানোর আগে';

  @override
  String get ctxRandom => 'অন্য যেকোনো সময়';

  @override
  String get relMother => 'মা';

  @override
  String get relFather => 'বাবা';

  @override
  String get relSon => 'ছেলে';

  @override
  String get relDaughter => 'মেয়ে';

  @override
  String get relGrandmother => 'দাদি/নানি';

  @override
  String get relGrandfather => 'দাদা/নানা';

  @override
  String get relBrother => 'ভাই';

  @override
  String get relSister => 'বোন';

  @override
  String get relHusband => 'স্বামী';

  @override
  String get relWife => 'স্ত্রী';

  @override
  String get relOther => 'অন্যান্য';

  @override
  String unitsValue(String n) {
    return '$n ইউনিট';
  }

  @override
  String get owner => 'মালিক';

  @override
  String get familyLogin => 'পরিবারের লগইন';

  @override
  String get language => 'ভাষা';

  @override
  String get english => 'English';

  @override
  String get bangla => 'বাংলা';

  @override
  String get loginTitle => 'আপনার পরিবারের অ্যাকাউন্টে লগইন করুন';

  @override
  String get email => 'ইমেইল';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get typeEmail => 'আপনার ইমেইল ঠিকানা লিখুন।';

  @override
  String get typePassword => 'আপনার পাসওয়ার্ড লিখুন।';

  @override
  String get logIn => 'লগইন';

  @override
  String get websiteAddress => 'ওয়েবসাইটের ঠিকানা';

  @override
  String get websiteHelper =>
      'শুধু পরীক্ষার সংস্করণে। আসল অ্যাপে ওয়েবসাইট আগে থেকেই দেওয়া থাকে।';

  @override
  String get appNotConfigured =>
      'অ্যাপের এই কপিতে ওয়েবসাইটের ঠিকানা দেওয়া হয়নি। কোম্পানি থেকে অ্যাপটি আবার নিন।';

  @override
  String get typeWebsite => 'ওয়েবসাইটের ঠিকানা লিখুন।';

  @override
  String get loginHelp =>
      'অ্যাকাউন্ট নেই? কোম্পানির কাছে চান। পাসওয়ার্ড ভুলে গেছেন? পরিবারের মালিক \"পরিবারের লগইন\" থেকে নতুন পাসওয়ার্ড দিতে পারবেন, অথবা সাপোর্টে ফোন করুন।';

  @override
  String get showPassword => 'পাসওয়ার্ড দেখান';

  @override
  String get hidePassword => 'পাসওয়ার্ড লুকান';

  @override
  String get loginEnded => 'আপনার লগইন শেষ হয়ে গেছে। আবার লগইন করুন।';

  @override
  String get changePassword => 'পাসওয়ার্ড বদলান';

  @override
  String get logOut => 'লগআউট';

  @override
  String get tempPasswordNotice =>
      'আপনি একটি অস্থায়ী পাসওয়ার্ড ব্যবহার করছেন। চালিয়ে যেতে নিজের পাসওয়ার্ড দিন।';

  @override
  String get temporaryPassword => 'অস্থায়ী পাসওয়ার্ড';

  @override
  String get currentPassword => 'বর্তমান পাসওয়ার্ড';

  @override
  String get newPassword => 'নতুন পাসওয়ার্ড';

  @override
  String get newPasswordHelper => 'কমপক্ষে ৮ অক্ষর।';

  @override
  String get typeCurrentPassword => 'বর্তমান পাসওয়ার্ড লিখুন।';

  @override
  String get min8 => 'কমপক্ষে ৮ অক্ষর দিন।';

  @override
  String get newPasswordAgain => 'নতুন পাসওয়ার্ড আবার';

  @override
  String get passwordsDiffer => 'দুটি নতুন পাসওয়ার্ড এক নয়।';

  @override
  String get saveNewPassword => 'নতুন পাসওয়ার্ড সেভ করুন';

  @override
  String get passwordChanged => 'আপনার পাসওয়ার্ড বদলানো হয়েছে।';

  @override
  String get navHome => 'হোম';

  @override
  String get navMedicines => 'ওষুধ';

  @override
  String get navMembers => 'সদস্য';

  @override
  String get navHistory => 'ইতিহাস';

  @override
  String get navMore => 'আরও';

  @override
  String get boxes => 'বক্স';

  @override
  String get boxesSubtitle => 'অনলাইন অবস্থা, সেটিংস, বক্স পরীক্ষা';

  @override
  String get diabetesCare => 'ডায়াবেটিস যত্ন';

  @override
  String get diabetesSubtitle => 'গ্লুকোজের হিসাব, ইনসুলিনের সময়সূচি';

  @override
  String get familyLogins => 'পরিবারের লগইন';

  @override
  String get familyLoginsSubtitle => 'আত্মীয়দের আলাদা লগইন দিন';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get profileSubtitle => 'আপনার নাম আর পাসওয়ার্ড';

  @override
  String get notifications => 'নোটিফিকেশন';

  @override
  String get notificationsOn => 'চালু: ওষুধ বাদ পড়া, তাপমাত্রা, বক্স অফলাইন';

  @override
  String get notificationsDenied =>
      'বন্ধ। ফোনের সেটিংসে SmartMMS-এর নোটিফিকেশন চালু করুন।';

  @override
  String get notificationsNotSetUp => 'এই অ্যাপ সংস্করণে চালু করা হয়নি।';

  @override
  String get notificationsTurnOn => 'চালু করুন';

  @override
  String get notificationChannelName => 'সতর্কবার্তা';

  @override
  String get notificationChannelDesc =>
      'ওষুধ বাদ পড়া, তাপমাত্রা আর বক্স অফলাইন';

  @override
  String get logOutQuestion => 'লগআউট করবেন?';

  @override
  String get logOutMessage => 'আবার লগইন করতে ইমেইল আর পাসওয়ার্ড লাগবে।';

  @override
  String get addMedicine => 'ওষুধ যোগ করুন';

  @override
  String get noProblems => 'এই মুহূর্তে কোনো সমস্যা নেই।';

  @override
  String get addFirstMember => 'প্রথম সদস্য যোগ করুন';

  @override
  String get addFirstMemberMessage =>
      'যিনি ওষুধ খান তাকে যোগ করুন, তারপর তাকে একটি বক্স দিন।';

  @override
  String get addMember => 'সদস্য যোগ করুন';

  @override
  String get diabetic => 'ডায়াবেটিক';

  @override
  String get noBoxYet => 'এখনো বক্স নেই';

  @override
  String lastSeen(String time) {
    return 'শেষ দেখা $time';
  }

  @override
  String get temperatureAlarm => 'তাপমাত্রা সতর্কতা';

  @override
  String get clockNotSet => 'ঘড়ি ঠিক নেই';

  @override
  String get noMedicinesToday => 'আজ কোনো ওষুধ নেই।';

  @override
  String takenCount(String taken, String total) {
    return '$totalটির মধ্যে $takenটি খাওয়া হয়েছে';
  }

  @override
  String get noMembersYet => 'এখনো কোনো সদস্য নেই';

  @override
  String get noMembersMessage => 'পরিবারের যারা ওষুধ খান তাদের যোগ করুন।';

  @override
  String removeMemberTitle(String name) {
    return '$name-কে সরিয়ে দেবেন?';
  }

  @override
  String removeMemberMessage(String name) {
    return 'এতে $name-এর ওষুধ, ডোজের সময় আর ইতিহাস মুছে যাবে। বক্সটি আপনার পরিবারেই থাকবে এবং খালি হবে।';
  }

  @override
  String memberRemoved(String name) {
    return '$name-কে সরানো হয়েছে।';
  }

  @override
  String yearsOld(String n) {
    return '$n বছর';
  }

  @override
  String get general => 'সাধারণ';

  @override
  String diabeticType(String type) {
    return 'ডায়াবেটিক $type';
  }

  @override
  String boxInfo(String serial, String n) {
    return '$serial · $nটি খোপ';
  }

  @override
  String get editMember => 'সদস্যের তথ্য বদলান';

  @override
  String get name => 'নাম';

  @override
  String get typeName => 'একটি নাম লিখুন।';

  @override
  String get relationOptional => 'সম্পর্ক (ঐচ্ছিক)';

  @override
  String get relationHint => 'মা, বাবা, দাদি…';

  @override
  String get ageOptional => 'বয়স (ঐচ্ছিক)';

  @override
  String get colour => 'রং';

  @override
  String get notesOptional => 'নোট (ঐচ্ছিক)';

  @override
  String get diabeticMember => 'ডায়াবেটিক সদস্য';

  @override
  String get diabeticMemberHelp =>
      'ডায়াবেটিস যত্নের পাতা দেখাবে: গ্লুকোজের হিসাব আর ইনসুলিন।';

  @override
  String get diabetesTypeLabel => 'ডায়াবেটিসের ধরন';

  @override
  String get chooseDiabetesType => 'ডায়াবেটিসের ধরন বেছে নিন।';

  @override
  String get targetLow => 'সর্বনিম্ন লক্ষ্য (mg/dL)';

  @override
  String get targetHigh => 'সর্বোচ্চ লক্ষ্য (mg/dL)';

  @override
  String get box => 'বক্স';

  @override
  String get noFreeBox => 'এখন আপনার পরিবারের কোনো খালি বক্স নেই।';

  @override
  String get noBox => 'বক্স নেই';

  @override
  String get saveChanges => 'পরিবর্তন সেভ করুন';

  @override
  String memberAdded(String name) {
    return '$name-কে যোগ করা হয়েছে।';
  }

  @override
  String get changesSaved => 'পরিবর্তন সেভ হয়েছে।';

  @override
  String addFor(String name) {
    return '$name-এর জন্য যোগ করুন';
  }

  @override
  String get addMemberFirst => 'আগে একজন সদস্য যোগ করুন';

  @override
  String get medicinesBelongMessage =>
      'ওষুধ পরিবারের কোনো সদস্যের জন্য যোগ হয়।';

  @override
  String noMedicinesFor(String name) {
    return '$name-এর জন্য এখনো কোনো ওষুধ নেই';
  }

  @override
  String get switchedOff => 'বন্ধ করা';

  @override
  String get weekAtGlance => 'এক নজরে সপ্তাহ';

  @override
  String get time => 'সময়';

  @override
  String get testBox => 'বক্স পরীক্ষা';

  @override
  String get testSent =>
      'পরীক্ষা পাঠানো হয়েছে। পরের বার সংযোগ হলে বক্স বিপ দেবে আর প্রতিটি খোপের আলো জ্বলবে।';

  @override
  String noBoxForMember(String name) {
    return '$name-এর এখনো বক্স নেই। সদস্য পাতা থেকে বক্স দিন, তাহলে বক্স মনে করিয়ে দেবে।';
  }

  @override
  String insulinWithType(String type) {
    return 'ইনসুলিন $type';
  }

  @override
  String get offWord => 'বন্ধ';

  @override
  String get onWord => 'চালু';

  @override
  String get stepWho => 'কে খাবেন';

  @override
  String get stepMedicine => 'ওষুধ';

  @override
  String get stepCompartment => 'খোপ';

  @override
  String get stepTimes => 'সময়';

  @override
  String get stepDaysDose => 'দিন আর ডোজ';

  @override
  String get stepCheck => 'যাচাই';

  @override
  String stepTitle(String n, String total, String title) {
    return 'ধাপ $n/$total: $title';
  }

  @override
  String get chooseWho => 'কে এই ওষুধ খাবেন বেছে নিন।';

  @override
  String get typeMedicineName => 'ওষুধের নাম লিখুন।';

  @override
  String get chooseInsulinType => 'ইনসুলিনের ধরন বেছে নিন।';

  @override
  String get chooseCompartment => 'একটি খোপ বেছে নিন (অথবা \"কোনো খোপ নয়\")।';

  @override
  String get addOneTime => 'অন্তত একটি সময় দিন।';

  @override
  String get chooseOneDay => 'অন্তত একটি দিন বেছে নিন।';

  @override
  String get typeUnits => 'ইনসুলিনের ইউনিট লিখুন (০.৫ থেকে ৩০০)।';

  @override
  String get typeDose => 'ডোজ লিখুন, যেমন \"১টি ট্যাবলেট\"।';

  @override
  String get endBeforeStart => 'শেষের তারিখ শুরুর তারিখের আগে হতে পারে না।';

  @override
  String get medicineSaved => 'ওষুধ সেভ হয়েছে';

  @override
  String get medicineName => 'ওষুধের নাম';

  @override
  String get strengthOptional => 'মাত্রা (ঐচ্ছিক)';

  @override
  String get tabletOrOther => 'ট্যাবলেট বা অন্য';

  @override
  String get insulinTypeLabel => 'ইনসুলিনের ধরন';

  @override
  String get whichCompartment => 'কোন খোপের আলো জ্বলবে?';

  @override
  String get emptyCompartment => 'খালি';

  @override
  String get reminderOnly => 'শুধু মনে করাবে, আলো জ্বলবে না';

  @override
  String memberHasNoBox(String name) {
    return '$name-এর এখনো বক্স নেই';
  }

  @override
  String compartmentN(String n) {
    return 'খোপ $n';
  }

  @override
  String get whenBeep => 'বক্স কখন বিপ দেবে? প্রতিটি চিপ একটি ডোজের সময়।';

  @override
  String get days => 'দিন';

  @override
  String get insulinUnits => 'ইনসুলিনের ইউনিট';

  @override
  String get unitsSuffix => 'ইউনিট';

  @override
  String get noDoseAdvice =>
      'ডাক্তারের প্রেসক্রিপশন থেকে ইউনিট লিখুন। SmartMMS ডোজের পরামর্শ দেয় না।';

  @override
  String get dose => 'ডোজ';

  @override
  String get doseDefault => '১টি ট্যাবলেট';

  @override
  String get meal => 'খাবার';

  @override
  String get startOptional => 'শুরু (ঐচ্ছিক)';

  @override
  String get endOptional => 'শেষ (ঐচ্ছিক)';

  @override
  String get notSet => 'দেওয়া হয়নি';

  @override
  String get who => 'কে';

  @override
  String get kind => 'ধরন';

  @override
  String get compartment => 'খোপ';

  @override
  String get times => 'সময়';

  @override
  String get dates => 'তারিখ';

  @override
  String get nowWord => 'এখন';

  @override
  String get noEnd => 'শেষ নেই';

  @override
  String get andWord => 'ও';

  @override
  String summaryNoBox(String name, String times) {
    return '$name-এর এখনো বক্স নেই। বক্স দেওয়া হলে $times-এ বিপ দেবে।';
  }

  @override
  String summaryNoSlot(String name, String times) {
    return '$name-এর বক্স $times-এ বিপ দেবে।';
  }

  @override
  String summarySlot(String name, String times, String slot) {
    return '$name-এর বক্স $times-এ বিপ দেবে আর খোপ $slot-এর আলো জ্বলবে।';
  }

  @override
  String get morning => 'সকাল';

  @override
  String get noon => 'দুপুর';

  @override
  String get evening => 'সন্ধ্যা';

  @override
  String get night => 'রাত';

  @override
  String get chooseTime => 'সময় বেছে নিন';

  @override
  String get otherTime => 'অন্য সময়';

  @override
  String get noTimeYet => 'এখনো কোনো সময় বেছে নেওয়া হয়নি।';

  @override
  String get editMedicine => 'ওষুধ বদলান';

  @override
  String get medicineOffNotice =>
      'এই ওষুধটি বন্ধ করা আছে। বক্স এর জন্য মনে করাবে না।';

  @override
  String switchOffTitle(String name) {
    return '$name বন্ধ করবেন?';
  }

  @override
  String get switchOffMessage =>
      'বক্স আর মনে করাবে না। ইতিহাস থাকবে। পরে আবার চালু করা যাবে।';

  @override
  String get switchOff => 'বন্ধ করুন';

  @override
  String get switchOn => 'চালু করুন';

  @override
  String switchedOffMsg(String name) {
    return '$name বন্ধ করা হয়েছে।';
  }

  @override
  String switchedOnMsg(String name) {
    return '$name চালু করা হয়েছে।';
  }

  @override
  String deleteMedicineTitle(String name) {
    return '$name মুছে ফেলবেন?';
  }

  @override
  String get deleteMedicineMessage =>
      'এতে ওষুধ, এর ডোজের সময় এবং ইতিহাস সব মুছে যাবে। ইতিহাস রাখতে চাইলে \"বন্ধ করুন\" ব্যবহার করুন।';

  @override
  String deletedMsg(String name) {
    return '$name মুছে ফেলা হয়েছে।';
  }

  @override
  String deleteTimeTitle(String time) {
    return '$time-এর ডোজের সময় মুছে ফেলবেন?';
  }

  @override
  String get deleteTimeMessage =>
      'এর ইতিহাসও মুছে যাবে। রাখতে চাইলে সময়টি বন্ধ করুন।';

  @override
  String get doseTimes => 'ডোজের সময়';

  @override
  String get addTimes => 'সময় যোগ করুন';

  @override
  String get noDoseTimes => 'এখনো কোনো ডোজের সময় নেই।';

  @override
  String get stopMedicine => 'এই ওষুধ বন্ধ করুন';

  @override
  String get stopMedicineHelp =>
      '\"বন্ধ করুন\" দিলে ইতিহাস থাকে। \"মুছে ফেলুন\" দিলে ওষুধ আর ইতিহাস চিরতরে মুছে যায়।';

  @override
  String get switchOnAgain => 'আবার চালু করুন';

  @override
  String get addDoseTimes => 'ডোজের সময় যোগ করুন';

  @override
  String get editDoseTime => 'ডোজের সময় বদলান';

  @override
  String get doseTimeRemoved => 'এই ডোজের সময়টি সরানো হয়েছে।';

  @override
  String get chooseATime => 'একটি সময় বেছে নিন।';

  @override
  String get typeTheUnits => 'ইনসুলিনের ইউনিট লিখুন।';

  @override
  String get typeTheDose => 'ডোজ লিখুন।';

  @override
  String get doseTimesSaved => 'ডোজের সময় সেভ হয়েছে।';

  @override
  String get noBoxMessage =>
      'কোম্পানি আপনার পরিবারকে বক্স দেয়। বক্সের অপেক্ষায় থাকলে সাপোর্টে ফোন করুন।';

  @override
  String get giveBoxTo => 'এই বক্সটি কাকে দেবেন';

  @override
  String givenTo(String name) {
    return 'বক্সটি $name-কে দেওয়া হয়েছে।';
  }

  @override
  String takeAwayTitle(String name) {
    return '$name-এর কাছ থেকে বক্স সরিয়ে নেবেন?';
  }

  @override
  String takeAwayMessage(String name) {
    return 'বক্স আর $name-কে মনে করাবে না। বক্সটি পরিবারেই থাকবে, অন্য কাউকে দেওয়া যাবে।';
  }

  @override
  String get takeAway => 'সরিয়ে নিন';

  @override
  String get boxFree => 'বক্সটি এখন খালি।';

  @override
  String get notGiven => 'এখনো কাউকে দেওয়া হয়নি';

  @override
  String get compartments => 'খোপ';

  @override
  String get lastSeenLabel => 'শেষ দেখা';

  @override
  String get wifiSignal => 'ওয়াই-ফাই সিগন্যাল';

  @override
  String get firmware => 'ফার্মওয়্যার';

  @override
  String get clock => 'ঘড়ি';

  @override
  String get clockCorrect => 'ঠিক আছে';

  @override
  String get temperature => 'তাপমাত্রা';

  @override
  String safeRange(String min, String max) {
    return 'নিরাপদ $min–$max °C';
  }

  @override
  String get settings => 'সেটিংস';

  @override
  String settingsSummary(
    String snooze,
    String missed,
    String buzzer,
    String sync,
  ) {
    return 'স্নুজ $snooze মিনিট · $missed মিনিট পরে বাদ · বাজার $buzzer · প্রতি $sync সেকেন্ডে সংযোগ';
  }

  @override
  String get testWaiting =>
      'পরীক্ষা বক্সের অপেক্ষায় আছে। বক্স পরের বার সংযোগ হলে চলবে।';

  @override
  String get giveTo => 'দিন…';

  @override
  String takeAwayFrom(String name) {
    return '$name-এর কাছ থেকে সরিয়ে নিন';
  }

  @override
  String get guideWifi => 'ওয়াই-ফাই';

  @override
  String get guideWifiText =>
      'ওয়াই-ফাই আমরা ঠিক করে দিই। বাসায় বক্সে বিদ্যুৎ দিন, এখানে \"অনলাইন\" দেখানো পর্যন্ত অপেক্ষা করুন (প্রায় এক মিনিট)। অফলাইন থাকলে বাসার ওয়াই-ফাই চলছে কিনা দেখুন, তারপর সাপোর্টে ফোন করুন।';

  @override
  String get guideButtons => 'দুটি বোতাম';

  @override
  String get guideConfirm =>
      '• Confirm: ওষুধ খাওয়া হয়েছে। আলো নিভে যায়, সবুজ আলো জ্বলে।';

  @override
  String get guideSnooze => '• Snooze: একটু পরে আবার মনে করাবে।';

  @override
  String get guideReset =>
      '• দুটি বোতাম ১৫ সেকেন্ড চেপে রাখলে: ফ্যাক্টরি রিসেট (শুধু সাপোর্ট বললে)।';

  @override
  String get guideLights => 'আলোর মানে';

  @override
  String get guideLight1 => '• কোনো খোপে হলুদ আলো: এখন এই খোপ থেকেই ওষুধ খান।';

  @override
  String get guideLight2 => '• হলুদ দ্রুত জ্বলা-নেভা: ইনসুলিনের সময়।';

  @override
  String get guideLight3 => '• হলুদ ধীরে জ্বলা-নেভা: স্নুজ করা।';

  @override
  String get guideLight4 => '• সবুজ: খাওয়া হয়েছে, ধন্যবাদ।';

  @override
  String get guideLight5 => '• লাল: একটি ডোজ বাদ পড়েছে।';

  @override
  String get guideLight6 =>
      '• লাল দুইবার করে জ্বলা: রাখার তাপমাত্রা নিরাপদ সীমার বাইরে।';

  @override
  String get guideLight7 =>
      '• বোর্ডে নীল আলো জ্বলা-নেভা: বক্স অফলাইন (মনে করানো তবুও চলবে)।';

  @override
  String get boxSettings => 'বক্সের সেটিংস';

  @override
  String get timezone => 'টাইমজোন';

  @override
  String currentOffset(String n) {
    return 'বর্তমান (UTC থেকে $n মিনিট)';
  }

  @override
  String get snooze => 'স্নুজ';

  @override
  String get minutes => 'মিনিট';

  @override
  String get seconds => 'সেকেন্ড';

  @override
  String get snoozeHelp => '১ থেকে ৩০ মিনিট।';

  @override
  String get missedAfter => 'কত মিনিট পরে বাদ ধরা হবে';

  @override
  String get missedHelp => '৫ থেকে ২৪০ মিনিট, স্নুজের চেয়ে বেশি।';

  @override
  String get checkIn => 'কতক্ষণ পর পর সংযোগ';

  @override
  String get checkInHelp => '১৫ থেকে ৬০০ সেকেন্ড।';

  @override
  String get buzzer => 'বাজার (শব্দ)';

  @override
  String get buzzerHelp => 'সময় হলে বিপ দেবে। বন্ধ = শুধু আলো।';

  @override
  String get watchTemp => 'রাখার তাপমাত্রা নজরে রাখুন';

  @override
  String get watchTempHelp =>
      'ইনসুলিন সাধারণত ২ থেকে ৮ °C-এ রাখা হয়। ওষুধের কাগজের নির্দেশনা মেনে চলুন।';

  @override
  String get lowestSafe => 'সর্বনিম্ন নিরাপদ';

  @override
  String get highestSafe => 'সর্বোচ্চ নিরাপদ';

  @override
  String get compartmentNames => 'খোপের নাম';

  @override
  String get compartmentNamesHelp =>
      'শুধু মানুষের জন্য। বক্স নম্বর দিয়েই খোপের আলো জ্বালায়।';

  @override
  String get saveSettings => 'সেটিংস সেভ করুন';

  @override
  String get settingsSaved =>
      'সেটিংস সেভ হয়েছে। বক্স পরের বার সংযোগ হলে নেবে।';

  @override
  String get downloadCsv => 'CSV ডাউনলোড';

  @override
  String get lastSevenDays => 'শেষ ৭ দিন';

  @override
  String get everyone => 'সবাই';

  @override
  String get everyStatus => 'সব অবস্থা';

  @override
  String get statusTaken => 'খাওয়া হয়েছে';

  @override
  String get statusMissed => 'বাদ পড়েছে';

  @override
  String get statusSnoozed => 'স্নুজ';

  @override
  String get statusWaiting => 'অপেক্ষায়';

  @override
  String get waitingSnoozed => 'অপেক্ষায় / স্নুজ';

  @override
  String get takenOnTime => 'সময়মতো খাওয়া';

  @override
  String get noDosesPeriod => 'এই সময়ে কোনো ডোজ নেই';

  @override
  String get previous => 'আগের';

  @override
  String get nextPage => 'পরের';

  @override
  String pageOf(String n, String total) {
    return 'পাতা $n/$total';
  }

  @override
  String get disclaimer =>
      'SmartMMS শুধু মনে করানো আর হিসাব রাখার সহায়ক। এটি ইনসুলিনের ডোজ হিসাব বা পরামর্শ দেয় না এবং এটি কোনো চিকিৎসা যন্ত্র নয়। ডাক্তারের প্রেসক্রিপশন মেনে চলুন।';

  @override
  String get noDiabeticMember => 'কোনো ডায়াবেটিক সদস্য নেই';

  @override
  String get noDiabeticMessage =>
      'এই পাতাগুলো ব্যবহার করতে সদস্য পাতায় কাউকে \"ডায়াবেটিক সদস্য\" হিসেবে চিহ্নিত করুন।';

  @override
  String get noReadingYet => 'এখনো গ্লুকোজের রিডিং নেই';

  @override
  String latestValue(String value, String date, String time) {
    return 'সর্বশেষ $value mg/dL · $date $time';
  }

  @override
  String get overview => 'সারসংক্ষেপ';

  @override
  String get glucoseLog => 'গ্লুকোজের হিসাব';

  @override
  String get glucoseFab => 'গ্লুকোজ';

  @override
  String get latestGlucose => 'সর্বশেষ গ্লুকোজ';

  @override
  String get noReadingAddFirst =>
      'এখনো রিডিং নেই। প্রথমটি যোগ করতে \"+ গ্লুকোজ\" চাপুন।';

  @override
  String target(String low, String high) {
    return 'লক্ষ্য $low–$high mg/dL';
  }

  @override
  String get todayInsulin => 'আজ: ইনসুলিন';

  @override
  String get noInsulinToday => 'আজ কোনো ইনসুলিন নেই।';

  @override
  String get todayOther => 'আজ: ট্যাবলেট ও অন্যান্য';

  @override
  String get noOtherToday => 'আজ আর কোনো ওষুধ নেই।';

  @override
  String get insulinStorage => 'ইনসুলিন রাখা';

  @override
  String get nowLabel => 'এখন';

  @override
  String get safeRangeLabel => 'নিরাপদ সীমা';

  @override
  String get average => 'গড়';

  @override
  String lastNDays(String n) {
    return 'শেষ $n দিন';
  }

  @override
  String get inRange => 'সীমার মধ্যে';

  @override
  String get readings => 'রিডিং';

  @override
  String get low => 'কম';

  @override
  String get high => 'বেশি';

  @override
  String get lowestHighest => 'সর্বনিম্ন–সর্বোচ্চ';

  @override
  String get inRangeExplain =>
      '\"সীমার মধ্যে\" = যত রিডিং সদস্যের লক্ষ্যের মধ্যে ছিল তার শতাংশ।';

  @override
  String get deleteReadingTitle => 'এই রিডিং মুছে ফেলবেন?';

  @override
  String daysN(String n) {
    return '$n দিন';
  }

  @override
  String get glucoseChartTitle => 'গ্লুকোজ (mg/dL)';

  @override
  String get noReadingsPeriod => 'এই সময়ে কোনো রিডিং নেই।';

  @override
  String byName(String name) {
    return '$name দিয়েছেন';
  }

  @override
  String get addInsulin => 'ইনসুলিন যোগ করুন';

  @override
  String get noInsulinYet => 'এখনো ইনসুলিন নেই';

  @override
  String diabetesCareOf(String name) {
    return 'ডায়াবেটিস যত্ন · $name';
  }

  @override
  String get addReading => 'গ্লুকোজ রিডিং যোগ করুন';

  @override
  String get editReading => 'গ্লুকোজ রিডিং বদলান';

  @override
  String get typeGlucose => 'গ্লুকোজের মান mg/dL-এ লিখুন।';

  @override
  String get glucose => 'গ্লুকোজ';

  @override
  String get whenMeasured => 'কখন মাপা হয়েছে';

  @override
  String get dateTime => 'তারিখ ও সময়';

  @override
  String get noteOptional => 'নোট (ঐচ্ছিক)';

  @override
  String get saveReading => 'রিডিং সেভ করুন';

  @override
  String readingSaved(String value) {
    return '$value mg/dL সেভ হয়েছে।';
  }

  @override
  String get loginsNotice =>
      'প্রত্যেক আত্মীয়কে আলাদা লগইন দিন। তারা ওষুধ দেখতে ও বদলাতে পারবেন, কিন্তু লগইন, সদস্য সরানো আর বক্স সরিয়ে নেওয়া শুধু আপনি পারবেন।';

  @override
  String get addLogin => 'লগইন যোগ করুন';

  @override
  String get loginCreated => 'লগইন তৈরি হয়েছে';

  @override
  String get newTempPassword => 'নতুন অস্থায়ী পাসওয়ার্ড';

  @override
  String get shownOnce =>
      'এই পাসওয়ার্ড শুধু একবার দেখানো হয়। এখনই পাঠিয়ে দিন।';

  @override
  String get copyMessage => 'বার্তা কপি করুন';

  @override
  String get loginOn => 'চালু';

  @override
  String switchOffLoginTitle(String name) {
    return '$name-এর লগইন বন্ধ করবেন?';
  }

  @override
  String switchOffLoginMessage(String name) {
    return '$name সাথে সাথে ওয়েবসাইট আর অ্যাপ থেকে লগআউট হয়ে যাবেন।';
  }

  @override
  String resetTitle(String name) {
    return '$name-এর জন্য নতুন অস্থায়ী পাসওয়ার্ড?';
  }

  @override
  String resetMessage(String name) {
    return '$name লগআউট হয়ে যাবেন এবং পরের লগইনে নতুন পাসওয়ার্ড দিতে হবে।';
  }

  @override
  String get makeNewPassword => 'নতুন পাসওয়ার্ড তৈরি করুন';

  @override
  String get tempPasswordOptional => 'অস্থায়ী পাসওয়ার্ড (ঐচ্ছিক)';

  @override
  String get tempPasswordHelper => 'খালি রাখলে নিজে থেকে তৈরি হবে।';

  @override
  String get createLogin => 'লগইন তৈরি করুন';

  @override
  String get scanPrescription => 'প্রেসক্রিপশন স্ক্যান করুন';

  @override
  String get typeItIn => 'নিজে লিখুন';

  @override
  String get addMedicineHow => 'কীভাবে যোগ করবেন?';

  @override
  String get scanSubtitle =>
      'ছবি তুলুন। অ্যাপ ওষুধগুলো পড়বে, আপনি মিলিয়ে নেবেন।';

  @override
  String get typeSubtitle => 'ধাপে ধাপে, একটি করে ওষুধ।';

  @override
  String get scanWhose => 'কার প্রেসক্রিপশন?';

  @override
  String get takePhoto => 'ছবি তুলুন';

  @override
  String get chooseFromGallery => 'গ্যালারি থেকে বেছে নিন';

  @override
  String get photoTips =>
      'প্রেসক্রিপশনটি সমান করে ভালো আলোতে রাখুন, পুরো পাতা যেন ছবিতে আসে।';

  @override
  String get readingPrescription => 'প্রেসক্রিপশন পড়া হচ্ছে…';

  @override
  String get readingTakesTime => 'এক মিনিট পর্যন্ত লাগতে পারে।';

  @override
  String get scanConsentTitle => 'প্রথম স্ক্যানের আগে';

  @override
  String get scanConsentText =>
      'ছবিটি SmartMMS ওয়েবসাইটে পাঠানো হয় এবং একটি AI সার্ভিস (Anthropic-এর Claude) সেটি পড়ে। ছবি সংরক্ষণ করা হয় না। আপনি মিলিয়ে না নেওয়া পর্যন্ত কিছুই যোগ হয় না।';

  @override
  String get iUnderstand => 'বুঝেছি';

  @override
  String get checkTitle => 'ওষুধগুলো মিলিয়ে নিন';

  @override
  String get checkEvery =>
      'যোগ করার আগে প্রতিটি ওষুধ প্রেসক্রিপশনের সাথে মিলিয়ে নিন। হাতের লেখা SmartMMS ভুল পড়তে পারে।';

  @override
  String prescriptionSays(String text) {
    return 'প্রেসক্রিপশনে লেখা: $text';
  }

  @override
  String get checkThis => 'মিলিয়ে নিন';

  @override
  String get noMedicinesFound =>
      'কোনো ওষুধ পাওয়া যায়নি। ছবি দেখে দেখে নিজে যোগ করুন।';

  @override
  String get addByHand => 'নিজে একটি ওষুধ যোগ করুন';

  @override
  String get timesOfDay => 'ঘড়ির সময়';

  @override
  String get compartmentsTitle => 'কোন সময়ে কোন খোপ';

  @override
  String get amount => 'পরিমাণ';

  @override
  String get unitLabel => 'একক';

  @override
  String get unitTablet => 'ট্যাবলেট';

  @override
  String get unitCapsule => 'ক্যাপসুল';

  @override
  String get unitMl => 'মিলি';

  @override
  String get unitTeaspoon => 'চা-চামচ';

  @override
  String get unitUnits => 'ইউনিট';

  @override
  String get unitDrops => 'ফোঁটা';

  @override
  String get unitPuffs => 'পাফ';

  @override
  String get unitSachet => 'স্যাশে';

  @override
  String get unitOther => 'ডোজ';

  @override
  String get durationDays => 'কত দিন';

  @override
  String get ongoingLabel => 'চলবে';

  @override
  String get insulinUnknown => 'জানা নেই';

  @override
  String addNMedicines(String n) {
    return '$nটি ওষুধ যোগ করুন';
  }

  @override
  String get addingMedicines => 'ওষুধ যোগ হচ্ছে…';

  @override
  String addedResult(String n) {
    return 'যোগ হয়েছে: $nটি';
  }

  @override
  String get notAddedResult => 'যোগ হয়নি:';

  @override
  String get nothingSelected => 'অন্তত একটি ওষুধ বেছে নিন।';

  @override
  String get typeNameForAll => 'বেছে নেওয়া প্রতিটি ওষুধের নাম লিখুন।';

  @override
  String chooseTimeFor(String name) {
    return '$name: অন্তত একটি সময় বেছে নিন।';
  }

  @override
  String typeAmountFor(String name) {
    return '$name: বেছে নেওয়া প্রতিটি সময়ের পরিমাণ লিখুন।';
  }

  @override
  String insulinUnitsFor(String name) {
    return '$name: ইনসুলিনের পরিমাণ ইউনিটের সংখ্যা হতে হবে।';
  }

  @override
  String chooseInsulinFor(String name) {
    return '$name: ইনসুলিনের ধরন বেছে নিন।';
  }

  @override
  String get tapToZoom => 'বড় করে দেখতে ছবিতে চাপুন';

  @override
  String get retakePhoto => 'আবার ছবি তুলুন';

  @override
  String get isInsulin => 'এটি ইনসুলিন';

  @override
  String get startsToday => 'আজ থেকে শুরু। দিন লেখা থাকলে নিজে থেকেই শেষ হবে।';

  @override
  String get memberLogin => 'সদস্যের নিজের লগইন';

  @override
  String get loginFor => 'এই লগইন কার জন্য';

  @override
  String get wholeFamily => 'পুরো পরিবার';

  @override
  String onlyOneMember(String name) {
    return 'শুধু $name (শুধু নিজের ওষুধ দেখবেন ও চালাবেন)';
  }

  @override
  String get loginForMemberHelp =>
      'সদস্যের নিজের লগইন শুধু ওই সদস্যকে দেখে। অন্য সদস্য দেখতে বা লগইন বানাতে পারে না।';

  @override
  String forMember(String name) {
    return '$name-এর জন্য';
  }

  @override
  String get giveOwnLoginThisPerson => 'এই মানুষটিকে নিজের লগইন দিন';

  @override
  String get ownLoginHelp =>
      'ঐচ্ছিক। নিজের ইমেইল আর পাসওয়ার্ড দিয়ে তিনি শুধু নিজের ওষুধ দেখবেন ও চালাবেন, পরিবারের বাকিদের নয়।';

  @override
  String get loginEmailLabel => 'তার ইমেইল';

  @override
  String get loginTempPasswordLabel => 'অস্থায়ী পাসওয়ার্ড (ঐচ্ছিক)';

  @override
  String get loginTempPasswordHelp =>
      'খালি রাখলে নিজে থেকে তৈরি হবে। প্রথম লগইনে তিনি নিজের পাসওয়ার্ড দেবেন।';

  @override
  String hasOwnLogin(String email, String state) {
    return 'নিজের লগইন: $email ($state)';
  }

  @override
  String get hasOwnLoginManage => 'এটি আরও → পরিবারের লগইন থেকে চালান।';

  @override
  String memberAddedWithLogin(String name) {
    return '$name-কে নিজের লগইনসহ যোগ করা হয়েছে।';
  }

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get saveName => 'নাম সেভ করুন';

  @override
  String get nameSaved => 'আপনার নাম সেভ হয়েছে।';

  @override
  String get familyLabel => 'পরিবার';

  @override
  String get role => 'ভূমিকা';

  @override
  String get website => 'ওয়েবসাইট';

  @override
  String get changeEmailHelp =>
      'ইমেইল বদলাতে পরিবারের মালিক বা কোম্পানিকে বলুন।';

  @override
  String get doseActionTaken => 'খেয়েছি';

  @override
  String get doseActionMissed => 'বাদ পড়েছে';

  @override
  String get doseTakenLate => 'দেরিতে খেয়েছি';

  @override
  String get doseMarkedTaken => 'খাওয়া হয়েছে বলে সেভ হয়েছে। চমৎকার!';

  @override
  String get doseMarkedMissed => 'বাদ পড়েছে বলে সেভ হয়েছে।';

  @override
  String get doseActionFailed =>
      'সেভ করা যায়নি। SmartMMS খুলে আবার চেষ্টা করুন।';

  @override
  String get doseChannelName => 'ওষুধের রিমাইন্ডার';

  @override
  String get doseChannelDesc => 'ওষুধ খাওয়ার সময় হলে রিমাইন্ডার';

  @override
  String get reminders => 'ওষুধের রিমাইন্ডার';

  @override
  String get remindersSubtitle => 'শব্দ, টেস্ট আর হোম স্ক্রিন উইজেট';

  @override
  String get reminderEnable => 'সময় হলে আমাকে মনে করিয়ে দিন';

  @override
  String get reminderEnableHelp =>
      'ওষুধের সময় হলে খেয়েছি ও বাদ পড়েছে বোতামসহ নোটিফিকেশন আসে।';

  @override
  String get reminderSound => 'শব্দ';

  @override
  String get reminderSoundHelp => 'রিমাইন্ডারের সঙ্গে শব্দ বাজবে';

  @override
  String get reminderVibrate => 'ভাইব্রেশন';

  @override
  String get reminderSoundChoose => 'শব্দ বেছে নিন';

  @override
  String get soundDefault => 'ফোনের ডিফল্ট';

  @override
  String get soundAlarm => 'অ্যালার্ম (জোরে)';

  @override
  String get soundChime => 'চাইম';

  @override
  String get soundBell => 'ঘণ্টা';

  @override
  String get soundBeep => 'বিপ';

  @override
  String get reminderTest => 'টেস্ট রিমাইন্ডার পাঠান';

  @override
  String get reminderTestTitle => 'টেস্ট রিমাইন্ডার';

  @override
  String get reminderTestBody => 'আপনার ওষুধের রিমাইন্ডার এমন দেখাবে ও শোনাবে।';

  @override
  String get reminderBoxNote =>
      'বক্স আর এই ফোন একই ডোজ নিয়ন্ত্রণ করে। এখানে খেয়েছি চাপলে বক্সের পরের সংযোগে (প্রায় এক মিনিটে) বক্সের বাজনা থামবে। বক্সের বোতাম চাপলে এই ফোনেও আপডেট হবে।';

  @override
  String get widgetSection => 'হোম স্ক্রিন উইজেট';

  @override
  String get widgetHelp =>
      'যে ওষুধের সময় হয়েছে সেটি খেয়েছি ও বাদ পড়েছে বোতামসহ দেখায়। নিজেও যোগ করা যায়: হোম স্ক্রিনে চেপে ধরুন, তারপর উইজেট, তারপর SmartMMS।';

  @override
  String get widgetAdd => 'হোম স্ক্রিনে যোগ করুন';

  @override
  String get widgetAddManual =>
      'আপনার ফোন এখান থেকে যোগ করতে পারছে না। হোম স্ক্রিনে চেপে ধরুন, তারপর উইজেট, তারপর SmartMMS।';

  @override
  String get widgetNone => 'এখন কোনো ওষুধ খাওয়ার সময় নয়';

  @override
  String get widgetDue => 'ওষুধ খাওয়ার সময়';

  @override
  String get widgetNext => 'পরের ওষুধ';

  @override
  String get widgetAllDone => 'আজকের সব ওষুধ শেষ';

  @override
  String get widgetGood => 'চমৎকার! সব ওষুধ খাওয়া হয়েছে।';

  @override
  String widgetSomeMissed(String n) {
    return 'আজ $nটি বাদ পড়েছে';
  }

  @override
  String widgetMore(String n) {
    return 'আরও $nটি';
  }

  @override
  String widgetLastTaken(String medicine, String time) {
    return '✔ চমৎকার: $time-এ $medicine খাওয়া হয়েছে';
  }

  @override
  String widgetLastMissed(String medicine, String time) {
    return '✖ বাদ পড়েছে: $medicine ($time)';
  }

  @override
  String get widgetLogin => 'SmartMMS খুলে লগইন করুন';

  @override
  String get voiceSection => 'নিজের কণ্ঠস্বর';

  @override
  String get voiceHelp =>
      'দিনের প্রতিটি সময়ের জন্য একটি কণ্ঠ রেকর্ড করুন (যেমন \"খোকা, সকালে ওষুধ খেয়ে নাও\")। সেই সময়ে এই ফোন রিমাইন্ডারের শব্দের বদলে আপনার কণ্ঠ বাজাবে, ফোন সাইলেন্ট থাকলেও। কণ্ঠ শুধু এই ফোনেই থাকে।';

  @override
  String get voiceChannelName => 'নিজের কণ্ঠ';

  @override
  String get voiceMorning => 'সকাল (ভোর ৪টা – দুপুর ১২টা)';

  @override
  String get voiceNoon => 'দুপুর (১২টা – বিকাল ৪টা)';

  @override
  String get voiceEvening => 'সন্ধ্যা (বিকাল ৪টা – রাত ৮টা)';

  @override
  String get voiceNight => 'রাত (রাত ৮টা – ভোর ৪টা)';

  @override
  String get voiceNone => 'কোনো কণ্ঠ সেভ নেই – সাধারণ শব্দ বাজবে';

  @override
  String get voiceRecord => 'রেকর্ড করুন';

  @override
  String get voiceStop => 'থামান ও সেভ করুন';

  @override
  String get voiceRecording => 'রেকর্ড হচ্ছে… এখন বলুন (সর্বোচ্চ ৩০ সেকেন্ড)';

  @override
  String get voicePick => 'ফাইল বাছুন';

  @override
  String get voicePlay => 'শুনুন';

  @override
  String get voiceStopPlay => 'থামান';

  @override
  String get voiceDelete => 'মুছুন';

  @override
  String get voiceTest => 'রিমাইন্ডার হিসেবে পরীক্ষা';

  @override
  String get voiceSaved => 'কণ্ঠ সেভ হয়েছে।';

  @override
  String get voiceFailed => 'কণ্ঠ সেভ করা গেল না। আবার চেষ্টা করুন।';

  @override
  String get voiceNeedMic => 'কণ্ঠ রেকর্ড করতে মাইক্রোফোনের অনুমতি দিন।';

  @override
  String get voiceOldPhone =>
      'এই ফোনে (অ্যান্ড্রয়েড ৯ বা পুরনো) নিজের কণ্ঠ রিমাইন্ডারের শব্দ হিসেবে চলে না। সাধারণ শব্দ বাজবে।';

  @override
  String get voiceFileName => 'ফাইল থেকে কণ্ঠ';

  @override
  String get voiceRecordedName => 'রেকর্ড করা কণ্ঠ';
}
