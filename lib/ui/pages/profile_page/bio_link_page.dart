import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/box_input/input_label.dart';
import '../../widgets/box/black_box.dart';
import '../../widgets/button/btn_primary.dart';
import '../../../services/user_config/sessions_service.dart';
import '../../../services/user/user_service.dart';
import '../../../services/user/profile_session.dart';

class BioLinkPage extends StatefulWidget {
  const BioLinkPage({super.key});

  @override
  State<BioLinkPage> createState() => _BioLinkState();
}

class _BioLinkState extends State<BioLinkPage> {
  final TextEditingController bioController = TextEditingController();
  final TextEditingController linkController = TextEditingController();
  final ProfileSession _profileSession = ProfileSession.instance;
  final SessionService _sessionService = SessionService();
  final UserService _userService = UserService();
  final EditUserService _editUserService = EditUserService();
  final List<String> links = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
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
      bioController.text = _profileSession.bio;
      links.clear();
      links.addAll(_profileSession.links);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
              'Exception: ', '',
            ),
          ),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void addLink() {
    if (_isLoading || _isSaving) {
      return;
    }
    final link = linkController.text.trim();
    if (link.isEmpty) {
      return;
    }
    setState(() {
      links.add(link);
    });
    linkController.clear();
  }

  void deleteLink(int index) {
    if (_isLoading || _isSaving) {
      return;
    }
    setState(() {
      links.removeAt(index);
    });
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
    });
    try {
      await _sessionService.ensureValidSession();
      final newBio = bioController.text.trim();
      final newLinks = List<String>.from(links);
      final updatedUser = await _editUserService.updateUser(
        bio: newBio,
        links: newLinks,
      );
      final backendBio = updatedUser['bio']?.toString();
      final backendLinks = updatedUser['links'];
      final List<String> finalLinks = [];
      if (backendLinks is List) {
        for (final item in backendLinks) {
          if (item != null) {
            final link = item.toString().trim();
            if (link.isNotEmpty) {
              finalLinks.add(link);
            }
          }
        }
      } else {
        finalLinks.addAll(newLinks);
      }
      _profileSession.updateProfile(
        bio: backendBio ?? newBio,
        links: finalLinks,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bio dan link berhasil diperbarui.'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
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
    bioController.dispose();
    linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.aboutme, style: AppTextStyle.text17bold),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    InputLabel(
                      label: localizations.bio,
                      controller: bioController,
                      hintText: localizations.typing,
                      color: const Color(0xFF383838),
                    ),
                    InputLabel(
                      label: localizations.addsomeli,
                      controller: linkController,
                      hintText: localizations.https,
                      color: const Color(0xFF383838),
                      icon: Icons.add,
                      onPressed: addLink,
                    ),
                    ...List.generate(
                      links.length,
                      (index) => BlackBox(
                        label: '${localizations.link} ${index + 1}',
                        data: links[index],
                        color: const Color(0xFF181818),
                        icon: Icons.delete_outlined,
                        onPressed: () {
                          deleteLink(index);
                        },
                      ),
                    ),
                    BtnPrimary(
                      text: _isSaving ? 'Saving...' : localizations.save,
                      onPressed: _isSaving ? () {} : _saveProfile,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}