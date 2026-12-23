// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Estehlaky';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get login => 'Login';

  @override
  String get loginRequired => 'Login required';

  @override
  String get loginRequiredMessage => 'Please login to use this feature.';

  @override
  String get cancel => 'Cancel';

  @override
  String get appTagline => 'Know .. Plan .. Save';

  @override
  String get onboardingTitle1 => 'Track your consumption accurately';

  @override
  String get onboardingDescription1 =>
      'Know your electricity balance and consumption anytime';

  @override
  String get onboardingTitle2 => 'Control your consumption';

  @override
  String get onboardingDescription2 =>
      'Monitor your daily consumption and discover ways to save';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingCompletionError =>
      'Something went wrong. Please try again.';

  @override
  String get electricityUnderstood => 'Electricity, simply put';

  @override
  String get welcomeBack => 'Welcome back 👋';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get or => 'or';

  @override
  String get newHere => 'New here?';

  @override
  String get createAccount => 'Create an account';

  @override
  String get fullName => 'Full Name';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get signUpSubtitle => 'Enter your details to get started';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get byContinuingYouAgree => 'By continuing, you agree to our';

  @override
  String get termsAndPrivacyPolicy => 'Terms of Use and Privacy Policy';

  @override
  String get verifyPhoneNumber => 'Verify your phone number';

  @override
  String get enterCodeSentTo => 'Enter the code sent to';

  @override
  String resendCodeWithTimer(String time) {
    return 'Resend code ($time)';
  }

  @override
  String get verify => 'Verify';

  @override
  String get back => 'Back';

  @override
  String get enterCompleteOtp => 'Please enter the complete verification code';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get enterPhoneToReceiveOtp =>
      'Enter your Email to receive a verification code';

  @override
  String get sendCode => 'Send Code';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get createNewPassword => 'Create New Password';

  @override
  String get enterStrongPassword => 'Enter a strong password';

  @override
  String get newPassword => 'New Password';

  @override
  String get setPassword => 'Set Password';

  @override
  String get registrationSuccess => 'Registration Successful!';

  @override
  String get enjoyEstehlakyFeatures =>
      'You can now enjoy all the features of Estehlaky';

  @override
  String get goToDashboard => 'Go to Dashboard';

  @override
  String get emailOrPhone => 'Email or phone number';

  @override
  String get enterEmailPhonePassword =>
      'Please enter your email/phone and password.';

  @override
  String get enterEmail => 'Please enter your email';

  @override
  String get creatingAccount => 'Creating account...';

  @override
  String get pleaseFillAllFields => 'Please fill in all fields.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordResetSuccessfully => 'Password Reset Successfully';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'Your password has been changed successfully. You can now log in using your new password.';

  @override
  String get goToLogin => 'Go to Login';

  @override
  String get home => 'Home';

  @override
  String get insights => 'Insights';

  @override
  String get alerts => 'Alerts';

  @override
  String get settings => 'Settings';

  @override
  String get manageHomesAndMeters => 'Manage Homes & Meters';

  @override
  String get notificationsAndAlerts => 'Notifications & Alerts';

  @override
  String get subscriptions => 'Subscriptions';

  @override
  String get securityAndPrivacy => 'Security & Privacy';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get aboutApp => 'About App';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get twoFactorAuthentication => 'Two-Factor Authentication';

  @override
  String get twoFactorDescription =>
      'Add an extra layer of security to your Estehlaky account.\nEnter the verification code sent to you.';

  @override
  String get twoFactorInfo =>
      'You\'ll receive a verification code via email when you log in from a new device.';

  @override
  String get theme => 'Theme';

  @override
  String get choosePreferredTheme => 'Choose your preferred app theme';

  @override
  String get selectAppLanguage => 'Select your app language';

  @override
  String get privacyPriority => 'Your privacy is our priority';

  @override
  String get privacyDescription =>
      'We use industry-standard security measures to protect your data.';

  @override
  String get confirmEmailTitle => 'Confirm Email';

  @override
  String get confirmEmailDescription =>
      'Verify your email address to keep your account secure';

  @override
  String get verified => 'Verified';

  @override
  String get notVerified => 'Not Verified';

  @override
  String get failedToSendVerificationCode => 'Failed to send verification code';

  @override
  String get emailVerificationFailed => 'Email verification failed';

  @override
  String get verifyYourEmail => 'Verify Your Email';

  @override
  String get enterEmailVerificationCode =>
      'Enter the 6-digit verification code sent to your email.';

  @override
  String get disableTwoFactorTitle => 'Disable Two-Factor Authentication';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get confirm => 'Confirm';

  @override
  String get devicesTitle => 'Devices & Active Sessions';

  @override
  String get manageDevices => 'Manage Your Devices';

  @override
  String get manageDevicesDescription =>
      'Review devices signed in to your account and manage your active sessions.';

  @override
  String get activeSessions => 'Active Sessions';

  @override
  String sessionsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions',
    );
    return '$_temp0';
  }

  @override
  String get signOutDeviceTitle => 'Sign out device?';

  @override
  String get signOutDeviceConfirmation =>
      'Are you sure you want to sign out this session?';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutSuccess => 'Session signed out successfully.';

  @override
  String get signOutFailed => 'Failed to sign out.';

  @override
  String get lastActive => 'Last active';

  @override
  String get ipAddress => 'IP Address';

  @override
  String get started => 'Started';

  @override
  String get unknown => 'Unknown';

  @override
  String get unknownPlatform => 'Unknown platform';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get postmanDevice => 'Postman';

  @override
  String get androidDevice => 'Android Device';

  @override
  String get iphoneDevice => 'iPhone';

  @override
  String get windowsDevice => 'Windows Device';

  @override
  String get macDevice => 'Mac Device';

  @override
  String get linuxDevice => 'Linux Device';

  @override
  String get flutterDevice => 'Flutter App';

  @override
  String get unknownDevice => 'Unknown Device';

  @override
  String get unfamiliarSessionWarning =>
      'If you notice an unfamiliar session, sign it out immediately and consider changing your password.';

  @override
  String get failedToLoadSessions => 'Failed to load sessions.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noActiveSessions => 'No Active Sessions';

  @override
  String get noActiveSessionsDescription =>
      'There are currently no active sessions associated with your account.';

  @override
  String get manageDevicesSubtitle =>
      'Manage devices signed in to your account';

  @override
  String get twoFactorTitle => 'Two-Factor Authentication';

  @override
  String get verificationMethod => 'Verification method';

  @override
  String get email => 'Email';

  @override
  String get sms => 'SMS';

  @override
  String get enterVerificationCode => 'Enter verification code';

  @override
  String get incompleteVerificationCode =>
      'Please enter the complete verification code.';

  @override
  String get verifyAndContinue => 'Verify & Continue';

  @override
  String get profileLoadError => 'Failed to load profile';

  @override
  String get profileImagePickError => 'Failed to select profile image';

  @override
  String get profileUpdateSuccess => 'Profile updated successfully';

  @override
  String get pleaseEnterPhone => 'Please enter your phone number';

  @override
  String get invalidEgyptianPhone =>
      'Please enter a valid Egyptian mobile number';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get managePersonalDetails => 'Manage your personal details';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get yourEmailAddress => 'Your email address';

  @override
  String get enterPhoneNumber => 'Enter your phone number';

  @override
  String get accountSecurity => 'Account Security';

  @override
  String get manageAccountSecurity => 'Manage your account security';

  @override
  String get updatePersonalInformation => 'Update your personal information';

  @override
  String get changePassword => 'Change Password';

  @override
  String get changePasswordDescription =>
      'Create a strong password to keep your account secure.';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get pleaseEnterCurrentPassword => 'Please enter your current password';

  @override
  String get enterNewPassword => 'Enter your new password';

  @override
  String get pleaseEnterNewPassword => 'Please enter your new password';

  @override
  String get passwordMinimumLength => 'Password must be at least 8 characters';

  @override
  String get newPasswordMustBeDifferent =>
      'New password must be different from current password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get confirmYourNewPassword => 'Confirm your new password';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get passwordHint =>
      'Use at least 8 characters for your new password. A combination of letters, numbers, and symbols is recommended.';

  @override
  String get changingPassword => 'Changing Password...';

  @override
  String get passwordChangedSuccessfully =>
      'Your password has been changed successfully.';

  @override
  String get logoutConfirmation => 'Are you sure you want to logout?';

  @override
  String get logout => 'Logout';

  @override
  String get apiGeneralError => 'Something went wrong. Please try again later.';

  @override
  String get apiConnectionTimeout =>
      'Connection timed out. Please check your internet connection and try again.';

  @override
  String get apiNoConnection =>
      'No internet connection. Please check your network and try again.';

  @override
  String get apiSecurityError =>
      'A security error occurred. Please try again later.';

  @override
  String get apiRequestCancelled => 'The request was cancelled.';

  @override
  String get apiBadRequest =>
      'Invalid information. Please check your details and try again.';

  @override
  String get apiUnauthorized =>
      'Your session has expired or your credentials are invalid. Please log in again.';

  @override
  String get apiForbidden =>
      'You don\'t have permission to perform this action.';

  @override
  String get apiNotFound => 'The requested resource could not be found.';

  @override
  String get apiConflict =>
      'This request conflicts with existing information. Please check your details.';

  @override
  String get apiValidationError =>
      'Please check your information and try again.';

  @override
  String get apiTooManyRequests =>
      'Too many attempts. Please wait a moment before trying again.';

  @override
  String get apiServerError =>
      'The server is temporarily unavailable. Please try again in a few moments.';

  @override
  String get otpResentSuccessfully => 'A new verification code has been sent.';

  @override
  String get user => 'User';

  @override
  String get retry => 'Retry';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get emailAlreadyVerified => 'Your email is already verified.';

  @override
  String get passwordChangeFailed =>
      'Unable to change your password. Please check your current password and try again.';

  @override
  String get loginFailed =>
      'Invalid email/phone number or password. Please try again.';
}
