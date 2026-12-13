import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'dart:async';
import 'w_a_l_p/live_video_card.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/button/btn_mini.dart';

class MyRoomPage extends StatefulWidget {
  @override
  State<MyRoomPage> createState() => _MyRoomPageState();
}

class _MyRoomPageState extends State<MyRoomPage> {
  CameraController? _controller;
  Future<void>? _initializeCameraFuture;
  bool _isStartingLive = false;
  bool _isLive = false;
  String _countdownText = '';
  DateTime? _lastBackPressed;
  bool _allowGuestJoin = false;

  final List<Map<String, dynamic>> userJoin = [
    {
      'photo': 'https://i.pravatar.cc/150?img=2',
      'name': 'Michael Daniel Jeferson',
      'guest_photo': [],
      'viewers': 0
    }
  ];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );
    _controller = CameraController(
      frontCamera,
      ResolutionPreset.high,
    );
    _initializeCameraFuture = _controller!.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _startLive() async {
    setState(() {
      _isStartingLive = true;
    });
    for (int i = 5; i >= 1; i--) {
      setState(() {
        _countdownText = '$i';
      });
      await Future.delayed(const Duration(seconds: 1));
    }
    setState(() {
      _countdownText = AppLocalizations.of(context)!.letgo;
    });
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _isStartingLive = false;
      _isLive = true;
      _countdownText = '';
    });
  }

  Future<void> _closeLive() async {
    await _controller?.dispose();
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<bool> _showCloseLiveDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppLocalizations.of(context)!.endstream),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  BtnMini(
                    text: AppLocalizations.of(context)!.cancel,
                    color: Colors.transparent,
                    onPressed: () => Navigator.pop(context, false)
                  ),
                  BtnMini(
                    text: AppLocalizations.of(context)!.endLive,
                    onPressed: () => Navigator.pop(context, true)
                  )
                ],
              )
            ],
          )
        );
      },
    );
    return result ?? false;
  }

  void _toggleGuestJoin() {
    setState(() {
      _allowGuestJoin = !_allowGuestJoin;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _allowGuestJoin
              ? AppLocalizations.of(context)!.canguests
              : AppLocalizations.of(context)!.cannotguests
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: !_isLive,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          if (_isLive) {
            final now = DateTime.now();
            if (_lastBackPressed == null || now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
              _lastBackPressed = now;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!.closelive),
                  duration: Duration(seconds: 2),
                ),
              );
              return;
            }
            final close = await _showCloseLiveDialog();
            if (close) {
              await _closeLive();
            }
          }
        },
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                SizedBox(height: 60),
                _initializeCameraFuture == null
                  ? const Center(child: CircularProgressIndicator())
                  : FutureBuilder(
                      future: _initializeCameraFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return Transform.scale(
                            scale: 1.17,
                            child: CameraPreview(_controller!),
                          );
                        }
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                    ),
              ],
            ),
            if (!_isLive)
              Container(
                color: Colors.black.withOpacity(0.7),
              ),
            if (_isStartingLive)
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _countdownText,
                    key: ValueKey(_countdownText),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 100,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ),
            Padding(
              padding: EdgeInsets.only(top: 50),
              child: LiveVideoCard(
                profilehost: userJoin[0]['photo']!,
                username: userJoin[0]['name']!,
                profileGuest: List<String>.from(userJoin[0]['guest_photo']),
                viewerCount: userJoin[0]['viewers'],
                openGuest: _allowGuestJoin,
                onOpenJoinTap: _toggleGuestJoin
              )
            ),
            if (!_isStartingLive && !_isLive)
              Center(
                child: SizedBox(
                  width: 200,
                  height: 60,
                  child: BtnPrimary(
                    text: AppLocalizations.of(context)!.goLive,
                    onPressed: _startLive
                  )
                )
              )
          ],
        )
      )
    );
  }
}