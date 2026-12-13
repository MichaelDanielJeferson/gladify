// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:media_kit/media_kit.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:flutter/services.dart';
// import 'core/theme.dart';
// import 'state/auth_provider.dart';
// import 'state/language_provider.dart';
// import 'state/video_feed_provider.dart';
// import 'state/upload_queue_provider.dart';
// import 'state/explore_provider.dart';
// import 'routes.dart';
// import 'ui/pages/main_page.dart';
// import 'services/video/video_gallery_session.dart';
// import 'services/user/profile_sync_service.dart';
// import 'services/video/my_videos_sync_service.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   MediaKit.ensureInitialized();
//   final widgetsBinding = WidgetsBinding.instance;
//   FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
//   await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//   await VideoGallerySession.instance.clearOldSession();
//   final languageProvider = LanguageProvider();
//   await languageProvider.loadLocale();
//   await VideoGallerySession.instance.preloadInitial();
//   final videoFeedProvider = VideoFeedProvider();
//   await videoFeedProvider.loadInitial(
//     type: 'FOR_YOU',
//     requireAuth: false,
//   );
//   final uploadQueue = UploadQueueProvider()
//     ..onPublished = () async {
//       videoFeedProvider.refreshFeed(type: 'FOR_YOU');
//       await MyVideosSyncService.instance.refresh();
//     };
//   await uploadQueue.init();
//   await ProfileSyncService.instance.bootstrap();
//   final exploreProvider = ExploreProvider();
//   await exploreProvider.loadInitial();

//   FlutterNativeSplash.remove();
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       systemNavigationBarColor: Colors.black,
//       systemNavigationBarIconBrightness: Brightness.light,
//     ),
//   );

//   // Download video milik sendiri di background (tanpa await agar tidak
//   // menahan tampilan aplikasi). Hasilnya disimpan di MyVideosSession.
//   unawaited(MyVideosSyncService.instance.bootstrap());

//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => languageProvider),
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider.value(value: VideoGallerySession.instance),
//         ChangeNotifierProvider.value(value: videoFeedProvider),
//         ChangeNotifierProvider.value(value: uploadQueue),
//         ChangeNotifierProvider.value(value: exploreProvider),
//       ],
//       child: const MyApp(),
//     ),
//   );
// }

// class MyApp extends StatefulWidget {
//   const MyApp({Key? key}) : super(key: key);

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.detached) {
//       VideoGallerySession.instance.clearSession();
//     }
//     if (state == AppLifecycleState.resumed) {
//       context.read<UploadQueueProvider>().retryFailed();
//       VideoGallerySession.instance.retryIfNeeded();
//       ProfileSyncService.instance.refreshSilently();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final languageProvider = Provider.of<LanguageProvider>(context);

//     return MaterialApp(
//       title: 'Gladify',
//       locale: languageProvider.locale,
//       supportedLocales: AppLocalizations.supportedLocales,
//       localizationsDelegates: const [
//         AppLocalizations.delegate,
//         GlobalMaterialLocalizations.delegate,
//         GlobalWidgetsLocalizations.delegate,
//         GlobalCupertinoLocalizations.delegate,
//       ],
//       theme: darkTheme,
//       darkTheme: darkTheme,
//       themeMode: ThemeMode.dark,
//       debugShowCheckedModeBanner: false,
//       home: MainPage(),
//       onGenerateRoute: AppRoutes.generateRoute,
//     );
//   }
// }





import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:media_kit/media_kit.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'core/theme.dart';
import 'state/auth_provider.dart';
import 'state/language_provider.dart';
import 'state/video_feed_provider.dart';
import 'state/upload_queue_provider.dart';
import 'state/explore_provider.dart';
import 'routes.dart';
import 'ui/pages/main_page.dart';
import 'services/video/video_gallery_session.dart';
import 'services/user/profile_sync_service.dart';
import 'services/video/my_videos_sync_service.dart';
import 'services/upload/video_notifier.dart';
import 'services/portfolio/portfolio_session.dart';
import 'services/portfolio/portfolio_sync_service.dart';
import 'state/popular_tags_provider.dart';
import 'state/search_contact_provider.dart';
import 'state/popular_video_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await VideoNotifier.init();
  if (Platform.isAndroid) {
    final androidImpl = FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
  }
  final widgetsBinding = WidgetsBinding.instance;
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await VideoGallerySession.instance.clearOldSession();
  final languageProvider = LanguageProvider();
  await languageProvider.loadLocale();
  await VideoGallerySession.instance.preloadInitial();
  final videoFeedProvider = VideoFeedProvider();
  await videoFeedProvider.loadInitial(
    type: 'FOR_YOU',
    requireAuth: false,
  );
  final uploadQueue = UploadQueueProvider()
    ..onPublished = () async {
      videoFeedProvider.refreshFeed(type: 'FOR_YOU');
      await MyVideosSyncService.instance.refresh();
      unawaited(PortfolioSyncService.instance.bootstrap(force: true));
    };
  await uploadQueue.init();
  await ProfileSyncService.instance.bootstrap();
  unawaited(PortfolioSyncService.instance.bootstrap());
  final exploreProvider = ExploreProvider();
  await exploreProvider.loadInitial();
  FlutterNativeSplash.remove();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  unawaited(MyVideosSyncService.instance.bootstrap());
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => languageProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: VideoGallerySession.instance),
        ChangeNotifierProvider.value(value: videoFeedProvider),
        ChangeNotifierProvider.value(value: uploadQueue),
        ChangeNotifierProvider.value(value: exploreProvider),
        ChangeNotifierProvider(create: (_) => PopularTagsProvider()),
        ChangeNotifierProvider(create: (_) => ContactSearchProvider()),
        ChangeNotifierProvider(create: (_) => PopularVideoProvider()),
        ChangeNotifierProvider.value(value: PortfolioSession.instance),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      VideoGallerySession.instance.clearSession();
    }

    if (state == AppLifecycleState.resumed) {
      context.read<UploadQueueProvider>().retryFailed();
      VideoGallerySession.instance.retryIfNeeded();
      ProfileSyncService.instance.refreshSilently();

      // ============================================================
      // PORTFOLIO: refresh silent saat app kembali ke foreground
      // ============================================================
      unawaited(PortfolioSyncService.instance.bootstrap(force: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      title: 'Gladify',
      locale: languageProvider.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: darkTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      home: MainPage(),
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}