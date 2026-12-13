import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'dart:io';
import 'w_a_p_p/qrcornerborder.dart';
import 'w_a_p_p/btn_link_share.dart';
import '../../widgets/button/btn_looping.dart';
import '../../widgets/widget_lain/widget_profile.dart';

class ShareAccountPage extends StatefulWidget{
  @override
  _ShareAccountState createState() => _ShareAccountState();
}

class _ShareAccountState extends State<ShareAccountPage>{
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  Barcode? result;
  bool isScanned = false;
  String appName = '';
  int currentPage = 0;
  static const String qrLink =
      'https://www.figma.com/design/9cHSwtUFatCArXGB66XFP0/Untitled?node-id=0-1&p=f&t=bL4iRlnpUERxnJLB-0';

  void initState() {
    super.initState();
    _getAppInfo();
  }

  Future<void> _getAppInfo() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      appName = packageInfo.appName;
    });
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (isScanned) return;
      isScanned = true;
      result = scanData;
      controller.pauseCamera();
      _handleScannedQr(scanData.code ?? '');
    });
  }

  void _handleScannedQr(String qrData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text('QR Berhasil Dipindai'),
          content: Text(qrData),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                isScanned = false;
                controller?.resumeCamera();
              },
              child: const Text('Scan Lagi'),
            ),
          ],
        );
      },
    );
  }

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    }
    controller?.resumeCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: BtnLooping(
        btnTxt: true,
        topBarHeight: 35,
        texts: [
          AppLocalizations.of(context)!.yQR,
          AppLocalizations.of(context)!.sQR
        ],
        pages: [
          _buildQr(),
          _buildScanner()
        ]
      ),
    );
  }

  Widget _buildQr() {
    return Center(
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Michael Daniel Jeferson',
                        style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black
                        ),
                      ),
                      const SizedBox(height: 15),
                      QrCornerBorder(
                        child: QrImageView(
                          data: qrLink,
                          version: QrVersions.auto,
                          size: 250,
                          foregroundColor: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset('images/black_logo.png', scale: 3),
                          const SizedBox(width: 5),
                          Text(
                            '$appName', style: TextStyle(
                              color: Colors.black, fontSize: 15, fontFamily: 'Lobster'
                            )
                          ),
                        ],
                      )
                    ],
                  )
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 41),
                    child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: buildBtn(
                          () {},
                          FontAwesomeIcons.link.data,
                          AppLocalizations.of(context)!.copylink
                        )
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: buildBtn(
                          () {},
                          FontAwesomeIcons.share.data,
                          AppLocalizations.of(context)!.sharelink
                        )
                      )
                    ],
                  )
                )
              ],
            )
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: EdgeInsets.only(top: 60),
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50)
              ),
              child: WidgetProfile(imageUrl: 'https://i.pravatar.cc/150?img=1'),
            )
          )
        ],
      )
    );
  }

  Widget _buildScanner() {
    return Stack(
      children: [
        QRView(
          key: qrKey,
          onQRViewCreated: _onQRViewCreated,
          overlay: QrScannerOverlayShape(
            borderColor: Colors.blue,
            borderRadius: 12,
            borderLength: 30,
            borderWidth: 8,
            cutOutSize: 260,
          ),
        ),
        Positioned(
          bottom: 40,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              AppLocalizations.of(context)!.poicam,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}