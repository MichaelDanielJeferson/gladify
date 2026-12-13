import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'ui/pages/main_page.dart';
import 'ui/pages/landing_page/landing_page.dart';
import 'ui/pages/landing_page/term_condition.dart';
import 'ui/pages/landing_page/email_page.dart';
import 'ui/pages/landing_page/password_page.dart';
import 'ui/pages/landing_page/verifikasi_page.dart';
import 'ui/pages/landing_page/personal_data_page.dart';
import 'ui/pages/notification_page/notification_page.dart';
import 'ui/pages/live_page/list_live_page.dart';
import 'ui/pages/search_page/search_page.dart';
import 'ui/pages/profile_page/profile_page.dart';
import 'ui/pages/upload_content_page/choose_video.dart';
import 'ui/pages/chat_business_card/business_page.dart';
import 'ui/pages/chatting_page/chatting_page.dart';
import 'ui/pages/chat_business_card/search_contact_page.dart';
import 'ui/pages/upload_content_page/prepare_content_page.dart';
import 'ui/pages/upload_content_page/add_tagar_page.dart';
import 'ui/pages/settings_page/settings_page.dart';
import 'ui/pages/settings_page/account_center/account_center_page.dart';
import 'ui/pages/settings_page/privacy_page/privacy_page.dart';
import 'ui/pages/settings_page/language_page/language_page.dart';
import 'ui/pages/settings_page/block_page/block_page.dart';
import 'ui/pages/settings_page/helper_page/helper_page.dart';
import 'ui/pages/settings_page/about_page/about_page.dart';
import 'ui/pages/settings_page/account_center/your_account_page.dart';
import 'ui/pages/settings_page/account_center/change_email_page.dart';
import 'ui/pages/settings_page/account_center/change_password_page.dart';
import 'ui/pages/self_intro_page/self_intro_page.dart';
import 'ui/pages/live_page/live_page.dart';
import 'ui/pages/video_portfolio_page/portfolio_page.dart';
import 'ui/pages/chatting_page/settings_business_page.dart';
import 'ui/pages/chat_business_card/add_business_page.dart';
import 'ui/pages/video_conten_page/video_page.dart';
import 'ui/pages/profile_page/add_portfolio_page.dart';
import 'ui/pages/profile_page/follow_page.dart';
import 'ui/pages/profile_page/bio_link_page.dart';
import 'ui/pages/profile_page/share_account_page.dart';
import 'ui/pages/live_page/add_room_page.dart';
import 'ui/pages/live_page/my_room_page.dart';
import 'ui/pages/upload_content_page/w_a_u_c_p/prepare_content_args.dart';
import 'ui/pages/search_page/recommendation_page.dart';
import 'ui/pages/search_page/popular_video_page.dart';

class AppRoutes {
  static const String mainPage = "/main_page";
  static const String landingPage = "/landing_page";
  static const String termCondition = "/term_condition";
  static const String emailPage = "/email_page";
  static const String passwordPage = "/password_page";
  static const String verifikasiPage = "/verifikasi_page";
  static const String personalDataPage = "/personal_data_page";
  static const String listLivePage = "/list_live_page";
  static const String notificationPage = "/notification_page";
  static const String searchPage = "/search_page";
  static const String profilePage = "/profile_page";
  static const String chooseVideo = "/choose_video_page";
  static const String businessPage = "/business_page";
  static const String chattingPage = "/chatting_page";
  static const String searchContactPage = "/search_contact_page";
  static const String prepareContentPage = "/prepare_content_page";
  static const String addTagarPage = "/add_tagar_page";
  static const String settingsPage = "/settings_page";
  static const String accountCenterPage = "/account_center_page";
  static const String privacyPage = "/privacy_page";
  static const String languagePage = "/language_page";
  static const String blockPage = "/block_page";
  static const String helperPage = "/helper_page";
  static const String aboutPage = "/about_page";
  static const String yourAccountPage = "/your_account_page";
  static const String changePasswordPage = "/change_password_page";
  static const String changeEmailPage = "/change_email_page";
  static const String selfIntroPage = "/self_intro_page";
  static const String livePage = "/live_page";
  static const String portfolioPage = "/portfolio_page";
  static const String settingsBusinessPage = "/settings_business_page";
  static const String addBusinessPage = "/add_business_page";
  static const String videoPage = "/video_page";
  static const String addPortfolioPage = "/add_portfolio_page";
  static const String followPage = "/follow_page";
  static const String bioLinkPage = "/bio_link_page";
  static const String shareAccountPage = "/share_account_page";
  static const String addRoomPage = "/add_room_page";
  static const String myRoomPage = "/my_room_page";
  static const String recommendationPage = '/recommendation_page';
  static const String popularVideoPage = '/popular_video_page';
  
  static Route smoothRoute({required Widget page, RouteSettings? settings}) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 100),
      reverseTransitionDuration: const Duration(milliseconds: 100),
      pageBuilder: (context, animation, secondaryAnimation) {
        return page;
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        final slideAnimation = Tween<Offset>(begin: const Offset(0.02, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: slideAnimation,
            child: child,
          ),
        );
      },
    );
  }

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case mainPage: return smoothRoute(page: MainPage(), settings: settings);
      case landingPage: return smoothRoute(page: LandingPage(), settings: settings);
      case termCondition: return smoothRoute(page: TermCondition(), settings: settings);
      case emailPage: final args = settings.arguments as bool;
        return smoothRoute(
          page: EmailPage(
            isRegister: args,
          ),
          settings: settings,
        );
      case passwordPage: final args = settings.arguments as PasswordPageType;
        return smoothRoute(
          page: PasswordPage(
            type: args,
          ),
          settings: settings,
        );
      case AppRoutes.verifikasiPage: final type = settings.arguments as VerificationType;
        return MaterialPageRoute(
          builder: (_) => VerifikasiPage(type: type),
        );
      case personalDataPage: return smoothRoute(page: PersonalDataPage(), settings: settings);
      case notificationPage: return smoothRoute(page: NotificationPage(), settings: settings);
      case listLivePage: return smoothRoute(page: ListLivePage(), settings: settings);
      case searchPage: return smoothRoute(page: SearchPage(), settings: settings);
      case profilePage: final rawArgs = settings.arguments;
        ProfileSource source = ProfileSource.main;
        if (rawArgs is ProfilePageArgs) {
          source = rawArgs.source;
        } else if (rawArgs is ProfileSource) {
          source = rawArgs;
        }
        return smoothRoute(
          page: ProfilePage(source: source),
          settings: settings,
        );
      case chooseVideo: return smoothRoute(page: ChooseVideo(), settings: settings);
      case businessPage: return smoothRoute(page: BusinessPage(), settings: settings);
      case chattingPage: final args = settings.arguments as Map<String, dynamic>;
        return smoothRoute(
          page: ChattingPage(
            isGroup: args['isGroup'] ?? false,
            userId: args['userId'] ?? '',
            nama: args['title'] ?? '',
            userStatus: args['subtitle'] ?? '',
            image: args['image'] ?? '',
            businessDescription: args['businessDescription'] ?? '',
            members: args['members'] ?? const [],
          ),
          settings: settings,
        );
      case searchContactPage: return smoothRoute(page: SearchContactPage(), settings: settings);
      case prepareContentPage:
        final args = settings.arguments;
        File file;
        Uint8List? thumb;
        if (args is PrepareContentArgs) {
          file = args.file;
          thumb = args.thumbnail;
        } else if (args is File) {
          file = args;
          thumb = null;
        } else {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Invalid arguments')),
            ),
          );
        }
        return smoothRoute(
          page: PrepareContentPage(
            videoFile: file,
            thumbnail: thumb,
          ),
          settings: settings,
        );
      case addTagarPage: return smoothRoute(page: AddTagarPage(), settings: settings);
      case settingsPage: return smoothRoute(page: SettingsPage(), settings: settings);
      case accountCenterPage: return smoothRoute(page: AccountCenterPage(), settings: settings);
      case privacyPage: return smoothRoute(page: PrivacyPage(), settings: settings);
      case languagePage: return smoothRoute(page: LanguagePage(), settings: settings);
      case blockPage: return smoothRoute(page: BlockPage(), settings: settings);
      case helperPage: return smoothRoute(page: HelperPage(), settings: settings);
      case aboutPage: return smoothRoute(page: AboutPage(), settings: settings);
      case yourAccountPage: return smoothRoute(page: YourAccountPage(), settings: settings);
      case changeEmailPage: return smoothRoute(page: ChangeEmailPage(), settings: settings);
      case changePasswordPage: return smoothRoute(page: ChangePasswordPage(), settings: settings);
      case selfIntroPage: return smoothRoute(page: SelfIntroPage(), settings: settings);
      case livePage: return smoothRoute(page: LivePage(), settings: settings);
      case portfolioPage: return smoothRoute(page: PortfolioPage(), settings: settings);
      case settingsBusinessPage: final args = settings.arguments as Map<String, dynamic>;
        return smoothRoute(
          page: SettingsBusinessPage(
            image: args["image"],
            title: args["title"],
            businessDescription: args["businessDescription"],
            members: List<Map<String,dynamic>>.from(args["members"]),
          ),
          settings: settings
        );
      case addBusinessPage: return smoothRoute(page: AddBusinessPage(), settings: settings);
      case videoPage: return smoothRoute(page: VideoPage(), settings: settings);
      case addPortfolioPage: return smoothRoute(page: AddPortfolioPage(), settings: settings);
      case followPage: final initialIndex = settings.arguments as int? ?? 0;
        return smoothRoute(
          page: FollowPage(
            initialIndex: initialIndex
          ), 
          settings: settings
        );
      case bioLinkPage: return smoothRoute(page: BioLinkPage(), settings: settings);
      case shareAccountPage: return smoothRoute(page: ShareAccountPage(), settings: settings);
      case addRoomPage: return smoothRoute(page: AddRoomPage(), settings: settings);
      case myRoomPage: return smoothRoute(page: MyRoomPage(), settings: settings);
      case recommendationPage: return smoothRoute(page: RecommendationPage(), settings: settings);
      case AppRoutes.popularVideoPage: return smoothRoute(page: const PopularVideoPage(), settings: settings);
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                "Page Not Found",
              ),
            ),
          ),
        );
    }
  }
}
