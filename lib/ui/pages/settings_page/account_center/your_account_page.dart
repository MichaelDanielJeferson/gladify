import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/widget_lain/page_custom.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/button/btn_primary.dart';
import '../../../widgets/box_input/input_label.dart';
import '../../../widgets/widget_lain/circularimagepicker.dart';
import '../../../widgets/box/black_box.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../../services/user_config/sessions_service.dart';
import '../../../../services/user/user_service.dart';
import '../../../../services/upload/upload_service.dart';
import '../../../../services/user/profile_session.dart';

class YourAccountPage extends StatefulWidget {
  const YourAccountPage({super.key});

  @override
  State<YourAccountPage> createState() => _YourAccountState();
}

class _YourAccountState extends State<YourAccountPage> {
  final TextEditingController nameController = TextEditingController();
  final ProfileSession _profileSession = ProfileSession.instance;
  final EditUserService _editUserService = EditUserService();
  final SessionService _sessionService = SessionService();
  final UserService _userService = UserService();
  final UploadService _uploadService = UploadService();
  bool _isSaving = false;
  bool isEditing = false;
  bool isLoading = true;
  String? username;
  String? profileImageUrl;
  String? errorMessage;
  File? selectedProfileImage;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  // Future<void> _loadAccount() async {
  //   if (!mounted) return;
  //   setState(() {
  //     isLoading = true;
  //     errorMessage = null;
  //   });
  //   try {
  //     await _sessionService.ensureValidSession();
  //     final userData = await _userService.getCurrentUser();
  //     final fetchedUsername = userData['username']?.toString();
  //     final fetchedPhotoUrl = userData['photo_url']?.toString();
  //     if (!mounted) return;
  //     setState(() {
  //       username = fetchedUsername;
  //       profileImageUrl = fetchedPhotoUrl;
  //       nameController.text = fetchedUsername ?? '';
  //       selectedProfileImage = null;
  //       isLoading = false;
  //     });
  //     print('========================================');
  //     print('ACCOUNT DATA BERHASIL DIMUAT');
  //     print('========================================');
  //     print('Username: $username');
  //     print('Photo URL: $profileImageUrl');
  //     print('========================================');
  //   } catch (e) {
  //     print('========================================');
  //     print('GAGAL MEMUAT ACCOUNT');
  //     print('========================================');
  //     print('Error: $e');
  //     print('========================================');
  //     if (!mounted) return;
  //     setState(() {
  //       isLoading = false;
  //       errorMessage = e.toString().replaceFirst('Exception: ', '');
  //     });
  //   }
  // }


  Future<void> _loadAccount() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final userId = await _userService.getUserId();
      if (userId == null || userId.trim().isEmpty) {
        throw Exception(
          'User ID tidak ditemukan. Silakan login kembali.',
        );
      }
      if (!_profileSession.belongsToUser(userId.trim())) {
        throw Exception(
          'Data profile sementara tidak ditemukan.',
        );
      }
      if (!mounted) return;
      setState(() {
        username = _profileSession.username;
        profileImageUrl = _profileSession.photoUrl;
        nameController.text = _profileSession.username;
        selectedProfileImage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  void uploadProfileImage(File file) {
    print('========================================');
    print('FOTO BARU DIPILIH');
    print('========================================');
    print('File: ${file.path}');
    print('========================================');
    if (!mounted) return;
    setState(() {
      selectedProfileImage = file;
    });
  }

  // Future<void> _saveAccount() async {
  //   if (_isSaving) return;
  //   final newUsername = nameController.text.trim();
  //   if (newUsername.isEmpty) {
  //     setState(() {
  //       errorMessage = 'Username tidak boleh kosong.';
  //     });
  //     return;
  //   }
  //   setState(() {
  //     _isSaving = true;
  //     errorMessage = null;
  //   });
  //   try {
  //     print('SAVE ACCOUNT DIMULAI');
  //     print('STEP 1: CHECK SESSION');
  //     await _sessionService.ensureValidSession();
  //     print('SESSION VALID');
  //     String? finalPhotoUrl = profileImageUrl;
  //     if (selectedProfileImage != null) {
  //       print('STEP 2: UPLOAD FOTO');
  //       print('File: ${selectedProfileImage!.path}');
  //       finalPhotoUrl = await _uploadService.uploadFile(
  //         file: selectedProfileImage!,
  //         category: 'PHOTO',
  //       );
  //       print(
  //         'PHOTO URL: $finalPhotoUrl',
  //       );
  //     } else {
  //       print('STEP 2: TIDAK ADA FOTO BARU');
  //     }
  //     print('STEP 3: UPDATE ACCOUNT');
  //     final updatedData = await _editUserService.updateAccount(
  //       username: newUsername,
  //       photoUrl: finalPhotoUrl,
  //     );
  //     print('ACCOUNT UPDATE BERHASIL');
  //     print('Updated data: $updatedData');
  //     setState(() {
  //       username = newUsername;
  //       profileImageUrl = finalPhotoUrl;
  //       selectedProfileImage = null;
  //       isEditing = false;
  //     });
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Account berhasil diperbarui.'),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     print('GAGAL UPDATE ACCOUNT');
  //     print('Error: $e');
  //     setState(() {
  //       errorMessage = e.toString();
  //     });
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Gagal memperbarui account: $e'),
  //         ),
  //       );
  //     }
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _isSaving = false;
  //       });
  //     }
  //   }
  // }


  Future<void> _saveAccount() async {
    if (_isSaving) return;
    final cleanUsername = nameController.text.trim();
    if (cleanUsername.isEmpty) {
      setState(() {
        errorMessage = 'Username tidak boleh kosong.';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      errorMessage = null;
    });
    try {
      await _sessionService.ensureValidSession();
      String? finalPhotoUrl = profileImageUrl;
      if (selectedProfileImage != null) {
        finalPhotoUrl = await _uploadService.uploadFile(
          file: selectedProfileImage!,
          category: 'PHOTO',
        );
      }
      final updatedUser = await _editUserService.updateAccount(
        username: cleanUsername,
        photoUrl: finalPhotoUrl,
      );
      final backendUsername = updatedUser['username']?.toString();
      final backendPhotoUrl = updatedUser['photo_url']?.toString();
      _profileSession.updateProfile(
        username: backendUsername ?? cleanUsername,
        photoUrl: backendPhotoUrl ?? finalPhotoUrl,
      );
      if (!mounted) return;
      setState(() {
        username = backendUsername ?? cleanUsername;
        profileImageUrl = backendPhotoUrl ?? finalPhotoUrl;
        selectedProfileImage = null;
        isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profil berhasil diperbarui.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageCustom(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppLocalizations.of(context)!.yoAcc, style: AppTextStyle.text17bold),
      ),
      child: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 50),
              const SizedBox(height: 16),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              BtnPrimary(
                backgroundColor: Colors.white.withOpacity(0.1),
                text: 'Retry',
                onPressed: _loadAccount,
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          if (!isEditing) ...[
            WidgetProfile(
              imageUrl: profileImageUrl ?? '',
              size: 120,
            ),
            const SizedBox(height: 20),
            BlackBox(
              label: AppLocalizations.of(context)!.name,
              data: username ?? '',
            ),
          ],
          if (isEditing) ...[
            CustomImagePicker(
              width: 120,
              initialImage: profileImageUrl,
              onImageSelected: (file) {
                if (file != null) {
                  uploadProfileImage(file);
                }
              },
            ),
            const SizedBox(height: 20),
            InputLabel(
              label: AppLocalizations.of(context)!.name,
              hintText: AppLocalizations.of(context)!.wyn,
              controller: nameController,
            ),
          ],
          const SizedBox(height: 20),
          BtnPrimary(
            backgroundColor: isEditing
                ? Colors.pinkAccent.withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
            text: isEditing
                ? AppLocalizations.of(context)!.save
                : AppLocalizations.of(context)!.edit,
            onPressed: () {
              if (isEditing) {
                _saveAccount();
              } else {
                setState(() {
                  isEditing = true;
                });
              }
            },
          ),
        ],
      ),
    );
  }
}