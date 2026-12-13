import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:io';
// import 'custom_button_chat.dart';
import '../button/btn_icon.dart';
import '../box_input/custom_chat_comment.dart';
import 'media_picker.dart';
import 'package:mime/mime.dart';

class ChatInputBox extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final Function(String) onTextChanged;
  final VoidCallback onTextFieldTap;
  final bool isToggled;
  final VoidCallback? onKeyboardShown;
  final Function(String audioPath) onSendVoice; 
  final Function(File imageFile) onSendImage;
  final Function(File videoFile) onSendVideo;


  const ChatInputBox({
    Key? key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onTextChanged,
    required this.onTextFieldTap,
    required this.isToggled,
    required this.onKeyboardShown,
    required this.onSendVoice,
    required this.onSendImage,
    required this.onSendVideo
  }) : super(key: key);

  @override
  _ChatInputBoxState createState() => _ChatInputBoxState();
}

class _ChatInputBoxState extends State<ChatInputBox> {
  bool _isTextEmpty = true;
  FlutterSoundRecorder? _audioRecorder;
  bool _isRecorderInitialized = false;
  String? _recordedFilePath;
  bool _isRecording = false; 
  double _micButtonScale = 1.0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChangedController);
    _initializeRecorder();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChangedController);
    _audioRecorder?.closeRecorder();
    _audioRecorder = null;
    super.dispose();
  }

  void _onTextChangedController() {
    setState(() {
      _isTextEmpty = widget.controller.text.isEmpty;
    });
  }

  Future<void> _initializeRecorder() async {
    _audioRecorder = FlutterSoundRecorder();
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw RecordingPermissionException('Izin mikrofon tidak diberikan');
    }
    await _audioRecorder!.openRecorder();
    _isRecorderInitialized = true;
  }

  Future<void> _startRecording() async {
    if (!_isRecorderInitialized) return;
    final Directory tempDir = await getTemporaryDirectory();
    String path = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.aac';
    _recordedFilePath = path;
    await _audioRecorder!.startRecorder(
      toFile: path,
      codec: Codec.aacADTS,
    );
    setState(() {
      _isRecording = true;
      _micButtonScale = 2.0; 
    });
    debugPrint("Rekaman dimulai: $path");
  }

  Future<void> _stopRecording() async {
    if (!_isRecorderInitialized) return;
    await _audioRecorder!.stopRecorder();
    setState(() {
      _isRecording = false; 
      _micButtonScale = 1.0; 
    });
    debugPrint("Rekaman berhenti: $_recordedFilePath");
    if (_recordedFilePath != null) {
      widget.onSendVoice(_recordedFilePath!);
    }
  }

  void _showMediaPicker(BuildContext context) {
    widget.focusNode.unfocus();
    Future.delayed(Duration(milliseconds: 100), () { 
      showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return MediaPickerWidget(
            onMediaPicked: (File mediaFile) {
              Navigator.pop(context);
              String mimeType = lookupMimeType(mediaFile.path) ?? '';
              if (mimeType.startsWith('image/')) {
                widget.onSendImage(mediaFile);
              } else if (mimeType.startsWith('video/')) {
                widget.onSendVideo(mediaFile);
              } else {
                print('File type not supported: $mimeType');
              }
            },
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      child: Row(
        children: [
          const SizedBox(width: 5),
          Expanded(
            child: ChatComment(
              controller: widget.controller,
              focusNode: widget.focusNode,
              onTextFieldTap: widget.onTextFieldTap,
              onKeyboardShown: widget.onKeyboardShown,
              onTextChanged: widget.onTextChanged,
              hintText: AppLocalizations.of(context)!.tymess,
              maxLines: 3,
              minLines: 1,
            ),
          ),
          const SizedBox(width: 10),
          if (_isTextEmpty) ...[
            BtnIcon(
              icon: Icons.video_library,
              padding: EdgeInsets.all(7),
              onPressed: () => _showMediaPicker(context),
            ),
            const SizedBox(width: 10),
          ],
          Stack(
            children: [
              if (!_isTextEmpty)
                BtnIcon(
                  icon: FontAwesomeIcons.solidPaperPlane.data,
                  padding: EdgeInsets.all(7),
                  size: 20,
                  backgroundColor: Colors.pinkAccent,
                  onPressed: widget.onSend,
                ),
              if (_isTextEmpty)
                GestureDetector(
                  onLongPressStart: (_) async {
                    await _startRecording();
                  },
                  onLongPressEnd: (_) async {
                    await _stopRecording();
                  },
                  child: AnimatedScale( 
                    duration: const Duration(milliseconds: 200),
                    scale: _micButtonScale,
                    child: Container(
                      padding: EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.mic_rounded),
                    ),
                  ),
                ),
            ],
          )
        ],
      ),
    );
  }
}
