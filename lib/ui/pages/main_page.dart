import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'home_page/home_page.dart';
import 'chat_business_card/chat_card_page.dart';
import 'search_page/search_page.dart';
import 'profile_page/profile_page.dart';
import '../widgets/button/btn_main.dart';
import '../../routes.dart';
import '../../services/cek_login/auth_navigation.dart';
import '../../services/video/my_videos_sync_service.dart';

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  DateTime? _lastPressedAt;
  final GlobalKey<HomeState> homeKey = GlobalKey<HomeState>();

  Future<bool> _onWillPop() async {
    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
      });
      homeKey.currentState?.playCurrentVideo();
      return false;
    }
    if (_lastPressedAt == null ||
        DateTime.now().difference(_lastPressedAt!) > Duration(seconds: 2)) {
      _lastPressedAt = DateTime.now();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.doubleClickToExit),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _onItemTapped(int index) async {
    if (index == 0) {
      if (_selectedIndex == 0) {
        return;
      }
      homeKey.currentState?.playCurrentVideo();
      setState(() {
        _selectedIndex = index;
      });
      return;
    }
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    if (_selectedIndex == 0) {
      homeKey.currentState?.pauseAllVideos();
    }
    if (index == 3) {
      unawaited(MyVideosSyncService.instance.bootstrap());
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(key: homeKey),
      ChatCardPage(),
      SearchPage(),
      ProfilePage(source: ProfileSource.main),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMainNav(FontAwesomeIcons.house.data, AppLocalizations.of(context)!.home, 0),
                _buildMainNav(FontAwesomeIcons.solidComments.data, AppLocalizations.of(context)!.chattings, 1),
                _buildIconButton(FontAwesomeIcons.plus.data),
                _buildMainNav(FontAwesomeIcons.search.data, AppLocalizations.of(context)!.search, 2),
                _buildMainNav(FontAwesomeIcons.solidUser.data, AppLocalizations.of(context)!.profile, 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainNav(IconData icon, String label, int index) {
    return BtnMain(
      onPressed: () => _onItemTapped(index),
      icon: icon,
      iconColor: _selectedIndex == index
          ? Colors.white
          : Colors.white.withOpacity(0.5),
      label: label,
      txtColor: _selectedIndex == index
          ? Colors.white
          : Colors.white.withOpacity(0.5),
      fontWeight:
          _selectedIndex == index ? FontWeight.bold : FontWeight.normal,
    );
  }

  Widget _buildIconButton(IconData icon) {
    return Expanded(
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.yellowAccent.withOpacity(0.7),
              offset: const Offset(0, 3),
              blurRadius: 4,
            ),
            BoxShadow(
              color: Colors.purpleAccent.withOpacity(0.7),
              offset: const Offset(0, -3),
              blurRadius: 4,
            ),
            BoxShadow(
              color: Colors.pinkAccent.withOpacity(0.7),
              offset: const Offset(3, 0),
              blurRadius: 4,
            ),
            BoxShadow(
              color: Colors.pinkAccent.withOpacity(0.7),
              offset: const Offset(-3, 0),
              blurRadius: 4,
            ),
          ],
        ),
        child: IconButton(
          style: ButtonStyle(
            overlayColor: WidgetStatePropertyAll(
              Colors.transparent,
            ),
          ),
          onPressed: () async {
            await AuthNavigation.handleNavigation(
              context,
              AppRoutes.chooseVideo,
            );
          },
          icon: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}