import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('id')
  ];

  /// No description provided for @enteryourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your Email!'**
  String get enteryourEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'email_example@gmail.com'**
  String get email;

  /// No description provided for @textcontinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get textcontinue;

  /// No description provided for @enteryourpassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your Password!'**
  String get enteryourpassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'sd23!k849348'**
  String get password;

  /// No description provided for @forgetpassword.
  ///
  /// In en, this message translates to:
  /// **'Forget Password ?'**
  String get forgetpassword;

  /// No description provided for @inputcode.
  ///
  /// In en, this message translates to:
  /// **'Confirm your Email'**
  String get inputcode;

  /// No description provided for @verifyNewPass.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password Verification'**
  String get verifyNewPass;

  /// No description provided for @whsavcvyeciiye.
  ///
  /// In en, this message translates to:
  /// **'We have sent a verification code via your email, check it in your email.'**
  String get whsavcvyeciiye;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @crteNwPass.
  ///
  /// In en, this message translates to:
  /// **'Create New Password!'**
  String get crteNwPass;

  /// No description provided for @newPass.
  ///
  /// In en, this message translates to:
  /// **'New Password!'**
  String get newPass;

  /// No description provided for @oldPass.
  ///
  /// In en, this message translates to:
  /// **'Old Password!'**
  String get oldPass;

  /// No description provided for @emailList.
  ///
  /// In en, this message translates to:
  /// **'Email List!'**
  String get emailList;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @termCon.
  ///
  /// In en, this message translates to:
  /// **'Term & Condition'**
  String get termCon;

  /// No description provided for @tadhbpersonal.
  ///
  /// In en, this message translates to:
  /// **'This app is designed to help you build your personal brand and expand your network using AI technology to increase your earning potential. The AI will learn your preferences and personality based on the data you provide, such as :\n\n1.Chat history\n2.Types of content or videos that are frequently consumed\n3.Other relevant data that supports the user experience\n\nBy agreeing to these terms, you give AI permission to process and understand your needs based on the data collected. The security and privacy of your data will be strictly maintained, and only AI will have access to it for the purpose of optimizing your experience. Please note that AI can only provide more effective assistance if you authorize data processing in accordance with this policy. Click \"Agree\" to enable AI and maximize the benefits you can get from this app.'**
  String get tadhbpersonal;

  /// No description provided for @bypbrwg.
  ///
  /// In en, this message translates to:
  /// **'Build your personal branding and relationships with gladify'**
  String get bypbrwg;

  /// No description provided for @enternow.
  ///
  /// In en, this message translates to:
  /// **'Enter now !'**
  String get enternow;

  /// No description provided for @regis.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get regis;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @doubleClickToExit.
  ///
  /// In en, this message translates to:
  /// **'Double Click To Exit'**
  String get doubleClickToExit;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @chattings.
  ///
  /// In en, this message translates to:
  /// **'Chattings'**
  String get chattings;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @eYPD.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Personal Data'**
  String get eYPD;

  /// No description provided for @wyn.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get wyn;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @notif.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notif;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For You'**
  String get forYou;

  /// No description provided for @followed.
  ///
  /// In en, this message translates to:
  /// **'Followed'**
  String get followed;

  /// No description provided for @src.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get src;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @linkBio.
  ///
  /// In en, this message translates to:
  /// **'Link&Bio'**
  String get linkBio;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @selection.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get selection;

  /// No description provided for @groBus.
  ///
  /// In en, this message translates to:
  /// **'Group Business'**
  String get groBus;

  /// No description provided for @yourBus.
  ///
  /// In en, this message translates to:
  /// **'Your Business'**
  String get yourBus;

  /// No description provided for @searchBus.
  ///
  /// In en, this message translates to:
  /// **'Search Business'**
  String get searchBus;

  /// No description provided for @chatting.
  ///
  /// In en, this message translates to:
  /// **'Chatting'**
  String get chatting;

  /// No description provided for @typing.
  ///
  /// In en, this message translates to:
  /// **'Typing...'**
  String get typing;

  /// No description provided for @descrip.
  ///
  /// In en, this message translates to:
  /// **'Description:'**
  String get descrip;

  /// No description provided for @selVideo.
  ///
  /// In en, this message translates to:
  /// **'Select a Video'**
  String get selVideo;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @addHtyv.
  ///
  /// In en, this message translates to:
  /// **'Add #Hashtags to your video'**
  String get addHtyv;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Title'**
  String get addTitle;

  /// No description provided for @selHT.
  ///
  /// In en, this message translates to:
  /// **'Select a hashtag'**
  String get selHT;

  /// No description provided for @hashTags.
  ///
  /// In en, this message translates to:
  /// **'#Hashtags'**
  String get hashTags;

  /// No description provided for @use.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get use;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @moPopHt.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get moPopHt;

  /// No description provided for @used.
  ///
  /// In en, this message translates to:
  /// **' used'**
  String get used;

  /// No description provided for @sett.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sett;

  /// No description provided for @perInfPass.
  ///
  /// In en, this message translates to:
  /// **'Personal Data and Security'**
  String get perInfPass;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @langu.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get langu;

  /// No description provided for @helper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get helper;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @syplfamce.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language for a more comfortable experience'**
  String get syplfamce;

  /// No description provided for @ctdes.
  ///
  /// In en, this message translates to:
  /// **'Your data security is our top priority. Manage your data with ease and enjoy full control.'**
  String get ctdes;

  /// No description provided for @ycInfo.
  ///
  /// In en, this message translates to:
  /// **'Your Data'**
  String get ycInfo;

  /// No description provided for @ePNum.
  ///
  /// In en, this message translates to:
  /// **'Photos and Names'**
  String get ePNum;

  /// No description provided for @chemail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get chemail;

  /// No description provided for @olemneem.
  ///
  /// In en, this message translates to:
  /// **'Old emails and New emails'**
  String get olemneem;

  /// No description provided for @chpass.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get chpass;

  /// No description provided for @olPnpcp.
  ///
  /// In en, this message translates to:
  /// **'Old Password and New Password'**
  String get olPnpcp;

  /// No description provided for @yoAcc.
  ///
  /// In en, this message translates to:
  /// **'Your Account'**
  String get yoAcc;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @em.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get em;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'District/City'**
  String get city;

  /// No description provided for @lm.
  ///
  /// In en, this message translates to:
  /// **'Link Maps'**
  String get lm;

  /// No description provided for @chEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get chEmail;

  /// No description provided for @olEmail.
  ///
  /// In en, this message translates to:
  /// **'Old email'**
  String get olEmail;

  /// No description provided for @olEmailp.
  ///
  /// In en, this message translates to:
  /// **'Old email!'**
  String get olEmailp;

  /// No description provided for @newEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get newEmail;

  /// No description provided for @newEmailp.
  ///
  /// In en, this message translates to:
  /// **'New email!'**
  String get newEmailp;

  /// No description provided for @enOlPass.
  ///
  /// In en, this message translates to:
  /// **'Enter your old password'**
  String get enOlPass;

  /// No description provided for @cnNewpass.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get cnNewpass;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blkdDess.
  ///
  /// In en, this message translates to:
  /// **'The account you are currently blocking, and if you want to unblock you can cklik the x button'**
  String get blkdDess;

  /// No description provided for @blkDess.
  ///
  /// In en, this message translates to:
  /// **'You can select one or more accounts to block, then click the ✔︎ button in the top-right corner'**
  String get blkDess;

  /// No description provided for @splgn.
  ///
  /// In en, this message translates to:
  /// **'How to sign up / log in'**
  String get splgn;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps :'**
  String get steps;

  /// No description provided for @splgnDess.
  ///
  /// In en, this message translates to:
  /// **'1. Click any button on the main page\n2. Click the “Sign in with Google” button\n3. Then start signing up'**
  String get splgnDess;

  /// No description provided for @fgPassDess.
  ///
  /// In en, this message translates to:
  /// **'1. Go to the profile page\n2. Click the menu button in the upper-right corner\n3. Click the “Personal Information and Password” button\n4. Click the “Change Password” button\n5. Click the “Forgot Password” button in the top-right corner\n6. Enter the verification code sent via email\n7. Create a new password'**
  String get fgPassDess;

  /// No description provided for @upCont.
  ///
  /// In en, this message translates to:
  /// **'How to upload content'**
  String get upCont;

  /// No description provided for @upContDess.
  ///
  /// In en, this message translates to:
  /// **'1. Go to the homepage\n2. Click the + button located on the main navigation bar at the bottom of the screen\n3. Select the video you want to publish\n4. Add a title and #hashtags\n5. Then click the Upload button'**
  String get upContDess;

  /// No description provided for @trans.
  ///
  /// In en, this message translates to:
  /// **'How to make a transaction'**
  String get trans;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact us!!'**
  String get contact;

  /// No description provided for @contDess.
  ///
  /// In en, this message translates to:
  /// **'1. Do you have a problem?\n2. Do you have any suggestions?\n3. Do you have any feedback?\n4. Click the button below to start a live chat'**
  String get contDess;

  /// No description provided for @ourCom.
  ///
  /// In en, this message translates to:
  /// **'Our community'**
  String get ourCom;

  /// No description provided for @jNow.
  ///
  /// In en, this message translates to:
  /// **'Click to join'**
  String get jNow;

  /// No description provided for @skypp.
  ///
  /// In en, this message translates to:
  /// **'Enhance your privacy security to keep your privacy protected!'**
  String get skypp;

  /// No description provided for @chSt.
  ///
  /// In en, this message translates to:
  /// **'Chat Status'**
  String get chSt;

  /// No description provided for @chStDess.
  ///
  /// In en, this message translates to:
  /// **'This setting applies to your chat status, so if you disable it, statuses such as “online,” “offline,” and “typing” will not be visible to other users; however, if this feature remains enabled, your chat status will be visible to other users.'**
  String get chStDess;

  /// No description provided for @priAcc.
  ///
  /// In en, this message translates to:
  /// **'Privacy Account'**
  String get priAcc;

  /// No description provided for @priAccDess.
  ///
  /// In en, this message translates to:
  /// **'This setting controls your account\'s privacy status, so if you enable this feature, only your friends and followers will be able to view the content on your profile page, while others will not be able to see your content.'**
  String get priAccDess;

  /// No description provided for @sedet.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get sedet;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'portfolio'**
  String get port;

  /// No description provided for @pers.
  ///
  /// In en, this message translates to:
  /// **'personality'**
  String get pers;

  /// No description provided for @portPers.
  ///
  /// In en, this message translates to:
  /// **'Portfolio & Personality'**
  String get portPers;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @addPort.
  ///
  /// In en, this message translates to:
  /// **'Add to portfolio'**
  String get addPort;

  /// No description provided for @selDoc.
  ///
  /// In en, this message translates to:
  /// **'Select a document'**
  String get selDoc;

  /// No description provided for @exp.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get exp;

  /// No description provided for @portDesc.
  ///
  /// In en, this message translates to:
  /// **'Portfolio description'**
  String get portDesc;

  /// No description provided for @reqjoin.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get reqjoin;

  /// No description provided for @curepe.
  ///
  /// In en, this message translates to:
  /// **'Currently requesting permission'**
  String get curepe;

  /// No description provided for @crgr.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get crgr;

  /// No description provided for @busName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get busName;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @addlink.
  ///
  /// In en, this message translates to:
  /// **'Add a link'**
  String get addlink;

  /// No description provided for @enterlink.
  ///
  /// In en, this message translates to:
  /// **'Enter the link'**
  String get enterlink;

  /// No description provided for @makeadmin.
  ///
  /// In en, this message translates to:
  /// **'Make an Admin'**
  String get makeadmin;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @groupDes.
  ///
  /// In en, this message translates to:
  /// **'Group Description'**
  String get groupDes;

  /// No description provided for @clojobu.
  ///
  /// In en, this message translates to:
  /// **'Close the Join button'**
  String get clojobu;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave the Group'**
  String get leaveGroup;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @incpass.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get incpass;

  /// No description provided for @iagree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get iagree;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @createtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a title'**
  String get createtitle;

  /// No description provided for @livetitle.
  ///
  /// In en, this message translates to:
  /// **'Live Title'**
  String get livetitle;

  /// No description provided for @notfound.
  ///
  /// In en, this message translates to:
  /// **'Data not found'**
  String get notfound;

  /// No description provided for @letgo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get letgo;

  /// No description provided for @endstream.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to end the live stream?'**
  String get endstream;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @endLive.
  ///
  /// In en, this message translates to:
  /// **'Yes, End Live'**
  String get endLive;

  /// No description provided for @canguests.
  ///
  /// In en, this message translates to:
  /// **'Viewers can now request to join as guests'**
  String get canguests;

  /// No description provided for @cannotguests.
  ///
  /// In en, this message translates to:
  /// **'Viewers cannot join as guests'**
  String get cannotguests;

  /// No description provided for @closelive.
  ///
  /// In en, this message translates to:
  /// **'Tap again to close the live stream'**
  String get closelive;

  /// No description provided for @goLive.
  ///
  /// In en, this message translates to:
  /// **'Go Live'**
  String get goLive;

  /// No description provided for @folyou.
  ///
  /// In en, this message translates to:
  /// **'Just started following you'**
  String get folyou;

  /// No description provided for @folBack.
  ///
  /// In en, this message translates to:
  /// **'Follow back'**
  String get folBack;

  /// No description provided for @idr.
  ///
  /// In en, this message translates to:
  /// **'IDR.'**
  String get idr;

  /// No description provided for @ads.
  ///
  /// In en, this message translates to:
  /// **'Advertisement'**
  String get ads;

  /// No description provided for @videoads.
  ///
  /// In en, this message translates to:
  /// **'Target the right audience with video ads'**
  String get videoads;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @emptydata.
  ///
  /// In en, this message translates to:
  /// **'Empty data'**
  String get emptydata;

  /// No description provided for @aboutme.
  ///
  /// In en, this message translates to:
  /// **'About You & Link'**
  String get aboutme;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'About You'**
  String get bio;

  /// No description provided for @addsomeli.
  ///
  /// In en, this message translates to:
  /// **'Add social media links, website links, etc.'**
  String get addsomeli;

  /// No description provided for @https.
  ///
  /// In en, this message translates to:
  /// **'https:'**
  String get https;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @conpri.
  ///
  /// In en, this message translates to:
  /// **'This content is user-private'**
  String get conpri;

  /// No description provided for @yQR.
  ///
  /// In en, this message translates to:
  /// **'Your QR'**
  String get yQR;

  /// No description provided for @sQR.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get sQR;

  /// No description provided for @copylink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copylink;

  /// No description provided for @sharelink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get sharelink;

  /// No description provided for @poicam.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the user’s QR code'**
  String get poicam;

  /// No description provided for @gladiDess.
  ///
  /// In en, this message translates to:
  /// **'Gladify is a digital platform that helps individuals build their financial future through personal branding, business branding, business communities, and collaboration with the right business partners. Powered by machine learning technology, Gladify delivers smart, relevant recommendations to expand opportunities, strengthen networks, and drive more effective business growth. By integrating innovation, technology, and collaboration into a single ecosystem, Gladify serves as a trusted solution for unlocking potential and achieving success in the digital era.'**
  String get gladiDess;

  /// No description provided for @remo.
  ///
  /// In en, this message translates to:
  /// **' Read more'**
  String get remo;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **' Hide'**
  String get hide;

  /// No description provided for @visMis.
  ///
  /// In en, this message translates to:
  /// **'Vision & Mission'**
  String get visMis;

  /// No description provided for @vis.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get vis;

  /// No description provided for @visDess.
  ///
  /// In en, this message translates to:
  /// **'To become a trusted platform that empowers the community to build sustainable financial growth through potential development, collaboration, and the utilization of innovative technology.'**
  String get visDess;

  /// No description provided for @miss.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get miss;

  /// No description provided for @missDess.
  ///
  /// In en, this message translates to:
  /// **'Providing a digital platform that enables individuals to build their personal brands and develop their potential. Connecting users with relevant communities, mentors, and business partners to expand networks and collaboration opportunities. Leveraging Artificial Intelligence and Machine Learning technologies to deliver smart, personalized, and valuable recommendations to every user. Supporting business growth and entrepreneurship through access to information, opportunities, and an integrated ecosystem. Creating a secure, trusted digital environment focused on sustainable financial growth for all users.'**
  String get missDess;

  /// No description provided for @keyFeat.
  ///
  /// In en, this message translates to:
  /// **'Key Features'**
  String get keyFeat;

  /// No description provided for @hoPa.
  ///
  /// In en, this message translates to:
  /// **'Home Page'**
  String get hoPa;

  /// No description provided for @hoPaDess.
  ///
  /// In en, this message translates to:
  /// **'A platform where users introduce themselves and build personal or business brands through video content. Users can showcase their talents, expertise, skills, or creative work, which others can watch, like, and comment on. Interested parties can directly contact the content creator to explore opportunities for collaboration or partnership.'**
  String get hoPaDess;

  /// No description provided for @chPa.
  ///
  /// In en, this message translates to:
  /// **'Chat Page'**
  String get chPa;

  /// No description provided for @chPaDess.
  ///
  /// In en, this message translates to:
  /// **'A space for users to connect and communicate with others through private or group conversations. This feature fosters relationship-building, collaboration, and community, while also creating opportunities to find business partners.'**
  String get chPaDess;

  /// No description provided for @coPa.
  ///
  /// In en, this message translates to:
  /// **'Content Page'**
  String get coPa;

  /// No description provided for @coPaDess.
  ///
  /// In en, this message translates to:
  /// **'A feature that allows users to easily create and upload videos to share with all app users. This feature serves as a medium for sharing information, creative work, expertise, and activities through video content.'**
  String get coPaDess;

  /// No description provided for @sePa.
  ///
  /// In en, this message translates to:
  /// **'Search Page'**
  String get sePa;

  /// No description provided for @sePaDess.
  ///
  /// In en, this message translates to:
  /// **'A space that makes it easy for users to find other accounts, explore professional profiles, and view popular, inspiring, and useful content. This feature helps users broaden their horizons, build connections, and discover insights from creators and professionals across various fields.'**
  String get sePaDess;

  /// No description provided for @prPa.
  ///
  /// In en, this message translates to:
  /// **'Profile Page'**
  String get prPa;

  /// No description provided for @prPaDess.
  ///
  /// In en, this message translates to:
  /// **'It serves to display comprehensive user information—such as a photo, name, bio, links, follower and following counts, and a list of published video content and portfolio items. This page acts as the user\'s digital identity, allowing them to introduce themselves, their work, and their professionalism to other users.'**
  String get prPaDess;

  /// No description provided for @dSec.
  ///
  /// In en, this message translates to:
  /// **'Data security'**
  String get dSec;

  /// No description provided for @dSecDess.
  ///
  /// In en, this message translates to:
  /// **'We are committed to safeguarding user data through the implementation of robust security systems and reliable data management practices. We also continuously develop security technologies and standards to maintain user trust in the services we provide.'**
  String get dSecDess;

  /// No description provided for @comm.
  ///
  /// In en, this message translates to:
  /// **'comments'**
  String get comm;

  /// No description provided for @commDess.
  ///
  /// In en, this message translates to:
  /// **'Join the Gladify community, where users, creators, and developers share ideas, get help, provide feedback, and grow together with Gladify.'**
  String get commDess;

  /// No description provided for @abDe.
  ///
  /// In en, this message translates to:
  /// **'About Developer'**
  String get abDe;

  /// No description provided for @abDeDess.
  ///
  /// In en, this message translates to:
  /// **'Developed by:\n\nGladify Team\n\n© 2026 Gladify'**
  String get abDeDess;

  /// No description provided for @ver.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get ver;

  /// No description provided for @conus.
  ///
  /// In en, this message translates to:
  /// **'Click to contact us'**
  String get conus;

  /// No description provided for @mavid.
  ///
  /// In en, this message translates to:
  /// **'Maximum video'**
  String get mavid;

  /// No description provided for @second.
  ///
  /// In en, this message translates to:
  /// **'second.'**
  String get second;

  /// No description provided for @seVid.
  ///
  /// In en, this message translates to:
  /// **'Select a video'**
  String get seVid;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @wrcomm.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get wrcomm;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @lirep.
  ///
  /// In en, this message translates to:
  /// **'List of replies'**
  String get lirep;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @seen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seen;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get send;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @tymess.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get tymess;

  /// No description provided for @usna.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usna;

  /// No description provided for @emVerif.
  ///
  /// In en, this message translates to:
  /// **'Email Verification'**
  String get emVerif;

  /// No description provided for @aysywcyp.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change your password?'**
  String get aysywcyp;

  /// No description provided for @succ.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get succ;

  /// No description provided for @yesis.
  ///
  /// In en, this message translates to:
  /// **'Yes, I\'m sure'**
  String get yesis;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get confirm;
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
