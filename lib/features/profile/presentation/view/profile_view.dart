import 'dart:io';

import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/profile_form_widgets.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/profile_header.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/shimmer/profile_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  static const String _profileImageKey = 'profile_image_path';

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  final SecureStorageService _secureStorage = getIt<SecureStorageService>();

  File? _profileImage;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileCubit>().getProfile();
    });

    _loadProfileImage();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ==================== LOAD PROFILE IMAGE ====================

  Future<void> _loadProfileImage() async {
    try {
      final imagePath = await _secureStorage.get(_profileImageKey);

      if (imagePath.isEmpty) return;

      final imageFile = File(imagePath);

      if (!await imageFile.exists()) {
        await _secureStorage.delete(_profileImageKey);
        return;
      }

      if (!mounted) return;

      setState(() {
        _profileImage = imageFile;
      });
    } catch (e) {
      debugPrint('Failed to load profile image: $e');
    }
  }

  // ==================== PICK PROFILE IMAGE ====================

  Future<void> _pickProfileImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (pickedFile == null) return;

      final directory = await getApplicationDocumentsDirectory();

      final extension = pickedFile.path.contains('.')
          ? pickedFile.path.substring(pickedFile.path.lastIndexOf('.'))
          : '.jpg';

      final savedImagePath = '${directory.path}/profile_image$extension';

      final savedImage = await File(pickedFile.path).copy(savedImagePath);

      await _secureStorage.save(_profileImageKey, savedImage.path);

      if (!mounted) return;

      setState(() {
        _profileImage = savedImage;
      });
    } catch (e) {
      debugPrint('Failed to pick profile image: $e');

      if (!mounted) return;

      AppSnackBar.showError(
        context,
        message: AppLocalizations.of(context).profileImagePickError,
      );
    }
  }

  // ==================== PHONE NUMBER ====================

  String _normalizeEgyptianPhoneNumber(String phone) {
    final value = phone.trim().replaceAll(RegExp(r'[\s()-]'), '');

    if (value.startsWith('+20')) return value;

    if (value.startsWith('0020')) {
      return '+${value.substring(2)}';
    }

    if (value.startsWith('20')) {
      return '+$value';
    }

    if (value.startsWith('0')) {
      return '+20${value.substring(1)}';
    }

    return '+20$value';
  }

  String _getLocalPhoneNumber(String? phone) {
    if (phone == null || phone.trim().isEmpty) return '';

    final value = phone.trim().replaceAll(RegExp(r'[\s()-]'), '');

    if (value.startsWith('+20')) {
      return '0${value.substring(3)}';
    }

    if (value.startsWith('0020')) {
      return '0${value.substring(4)}';
    }

    if (value.startsWith('20')) {
      return '0${value.substring(2)}';
    }

    return value;
  }

  String? _validatePhoneNumber(String? value) {
    final localization = AppLocalizations.of(context);

    if (value == null || value.trim().isEmpty) {
      return localization.pleaseEnterPhone;
    }

    final phone = _normalizeEgyptianPhoneNumber(value);

    if (!RegExp(r'^\+201[0125][0-9]{8}$').hasMatch(phone)) {
      return localization.invalidEgyptianPhone;
    }

    return null;
  }

  // ==================== POPULATE PROFILE FIELDS ====================

  void _populateProfileFields(ProfileState state) {
    final profile = state.getProfile.data;

    if (profile == null) return;

    _nameController.text = profile.fullName;
    _emailController.text = profile.email;
    _phoneController.text = _getLocalPhoneNumber(profile.phone);

    context.read<ProfileCubit>().resetGetProfileState();
  }

  // ==================== HANDLE PROFILE UPDATE ====================

  void _handleProfileUpdate(ProfileState state) {
    final result = state.updateProfile;

    if (result.data != null) {
      final profile = result.data!;

      _nameController.text = profile.fullName;
      _phoneController.text = _getLocalPhoneNumber(profile.phone);
      _emailController.text = profile.email;

      AppSnackBar.showSuccess(
        context,
        message: AppLocalizations.of(context).profileUpdateSuccess,
      );

      context.read<ProfileCubit>().resetUpdateProfileState();
    } else if (result.errorMessage != null) {
      AppSnackBar.showError(context, message: result.errorMessage!);

      context.read<ProfileCubit>().resetUpdateProfileState();
    }
  }

  // ==================== UPDATE PROFILE ====================

  void _onUpdatePressed() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final request = UpdateProfileRequestModel(
      fullName: _nameController.text.trim(),
      phoneNumber: _normalizeEgyptianPhoneNumber(_phoneController.text),
      profilePictureUrl: null,
      language: Localizations.localeOf(context).languageCode,
      deviceId: null,
    );

    context.read<ProfileCubit>().updateProfile(request);
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.getProfile != current.getProfile ||
          previous.updateProfile != current.updateProfile,

      listener: (context, state) {
        // GET PROFILE SUCCESS
        if (state.getProfile.data != null) {
          _populateProfileFields(state);
        }
        // GET PROFILE ERROR
        else if (state.getProfile.errorMessage != null) {
          AppSnackBar.showError(
            context,
            message: state.getProfile.errorMessage!,
          );

          context.read<ProfileCubit>().resetGetProfileState();
        }

        // UPDATE PROFILE
        if (state.updateProfile.data != null ||
            state.updateProfile.errorMessage != null) {
          _handleProfileUpdate(state);
        }
      },

      builder: (context, state) {
        final localization = AppLocalizations.of(context);
        Theme.of(context).colorScheme;
        if (state.getProfile.isLoading) {
          return const ProfileShimmer();
        }

        return Stack(
          children: [
            Scaffold(
              body: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PROFILE HEADER
                      ProfileHeader(
                        name: _nameController.text,
                        profileImage: _profileImage,
                        onPickImage: _pickProfileImage,
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // PERSONAL INFORMATION
                            ProfileFormWidgets.buildSectionTitle(
                              context,
                              localization.personalInformation,
                              localization.managePersonalDetails,
                              Icons.person_outline_rounded,
                            ),

                            const SizedBox(height: 16),

                            ProfileFormWidgets.buildProfileCard(
                              context,
                              children: [
                                // FULL NAME
                                ProfileFormWidgets.buildTextField(
                                  context,
                                  label: localization.fullName,
                                  hint: localization.enterFullName,
                                  controller: _nameController,
                                  icon: Icons.person_outline_rounded,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return localization.pleaseEnterName;
                                    }

                                    return null;
                                  },
                                ),

                                ProfileFormWidgets.buildDivider(),

                                // EMAIL
                                ProfileFormWidgets.buildTextField(
                                  context,
                                  label: localization.emailAddress,
                                  hint: localization.yourEmailAddress,
                                  controller: _emailController,
                                  icon: Icons.email_outlined,
                                  readOnly: true,
                                ),

                                ProfileFormWidgets.buildDivider(),

                                // PHONE NUMBER
                                ProfileFormWidgets.buildTextField(
                                  context,
                                  label: localization.phoneNumber,
                                  hint: localization.enterPhoneNumber,
                                  controller: _phoneController,
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  validator: _validatePhoneNumber,
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // ACCOUNT SECURITY
                            ProfileFormWidgets.buildSectionTitle(
                              context,
                              localization.accountSecurity,
                              localization.manageAccountSecurity,
                              Icons.security_rounded,
                            ),

                            const SizedBox(height: 16),

                            ProfileFormWidgets.buildChangePasswordCard(
                              context,
                              onTap: () {
                                context.push(AppRoutes.changePassword);
                              },
                            ),

                            const SizedBox(height: 20),

                            ProfileFormWidgets.buildSecurityHint(context),
                          ],
                        ),
                      ),

                      // UPDATE BUTTON
                      ProfileFormWidgets.buildBottomButton(
                        isLoading: state.updateProfile.isLoading,
                        onPressed: _onUpdatePressed,
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // FULL SCREEN GET PROFILE LOADING OVERLAY
          ],
        );
      },
    );
  }
}
