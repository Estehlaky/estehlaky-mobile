import 'dart:io';

import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/profile_form_widgets.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/profile_header.dart';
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

    // Load profile data from API when screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileCubit>().getProfile();
      }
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to select profile image')),
      );
    }
  }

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

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }

    final phone = _normalizeEgyptianPhoneNumber(value);

    if (!RegExp(r'^\+201[0125][0-9]{8}$').hasMatch(phone)) {
      return 'Please enter a valid Egyptian mobile number';
    }

    return null;
  }

  // void _handleGetProfile(ProfileState state) {
  //   final result = state.getProfile;

  //   if (result.data != null) {
  //     final profile = result.data!;

  //     setState(() {
  //       _nameController.text = profile.fullName;
  //       _emailController.text = profile.email;
  //       _phoneController.text = profile.phone ?? '';
  //     });

  //     context.read<ProfileCubit>().resetGetProfileState();
  //   } else if (result.errorMessage != null) {
  //     ScaffoldMessenger.of(context)
  //       ..hideCurrentSnackBar()
  //       ..showSnackBar(
  //         SnackBar(
  //           content: Text(result.errorMessage!),
  //           behavior: SnackBarBehavior.floating,
  //           backgroundColor: Colors.red,
  //         ),
  //       );

  //     context.read<ProfileCubit>().resetGetProfileState();
  //   }
  // }

  void _handleProfileUpdate(ProfileState state) {
    final result = state.updateProfile;

    if (result.data != null) {
      final profile = result.data!;

      setState(() {
        _nameController.text = profile.fullName;
        _phoneController.text = profile.phone ?? '';
        _emailController.text = profile.email;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
          ),
        );

      context.read<ProfileCubit>().resetUpdateProfileState();
    } else if (result.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(result.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );

      context.read<ProfileCubit>().resetUpdateProfileState();
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.getProfile != current.getProfile ||
          previous.updateProfile != current.updateProfile,
      listener: (context, state) {
        // Handle GET response.
        if (state.getProfile.data != null) {
          final profile = state.getProfile.data!;

          setState(() {
            _nameController.text = profile.fullName;
            _emailController.text = profile.email;
            _phoneController.text = profile.phone ?? '';
          });

          context.read<ProfileCubit>().resetGetProfileState();
        } else if (state.getProfile.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.getProfile.errorMessage!)),
          );

          context.read<ProfileCubit>().resetGetProfileState();
        }

        // Handle PUT response.
        if (state.updateProfile.data != null ||
            state.updateProfile.errorMessage != null) {
          _handleProfileUpdate(state);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileHeader(
                    name: _nameController.text,
                    profileImage: _profileImage,
                    onPickImage: _pickProfileImage,
                  ),

                  if (state.getProfile.isLoading)
                    const LinearProgressIndicator(),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProfileFormWidgets.buildSectionTitle(
                          context,
                          'Personal Information',
                          'Manage your personal details',
                          Icons.person_outline_rounded,
                        ),

                        const SizedBox(height: 16),

                        ProfileFormWidgets.buildProfileCard(
                          context,
                          children: [
                            ProfileFormWidgets.buildTextField(
                              context,
                              label: 'Full Name',
                              hint: 'Enter your full name',
                              controller: _nameController,
                              icon: Icons.person_outline_rounded,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),

                            ProfileFormWidgets.buildDivider(),

                            ProfileFormWidgets.buildTextField(
                              context,
                              label: 'Email Address',
                              hint: 'Your email address',
                              controller: _emailController,
                              icon: Icons.email_outlined,
                              readOnly: true,
                            ),

                            ProfileFormWidgets.buildDivider(),

                            ProfileFormWidgets.buildTextField(
                              context,
                              label: 'Phone Number',
                              hint: 'Enter your phone number',
                              controller: _phoneController,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              validator: _validatePhoneNumber,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        ProfileFormWidgets.buildSectionTitle(
                          context,
                          'Account Security',
                          'Manage your account security',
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

                  ProfileFormWidgets.buildBottomButton(
                    isLoading: state.updateProfile.isLoading,
                    onPressed: _onUpdatePressed,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
