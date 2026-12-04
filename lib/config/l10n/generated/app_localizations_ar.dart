// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'استهلاكي';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginRequired => 'تسجيل الدخول مطلوب';

  @override
  String get loginRequiredMessage => 'يرجى تسجيل الدخول لاستخدام هذه الميزة.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get appTagline => 'اعرف .. خطط .. وفر';

  @override
  String get onboardingTitle1 => 'تابع استهلاكك بدقة';

  @override
  String get onboardingDescription1 => 'اعرف رصيد الكهرباء واستهلاكك في أي وقت';

  @override
  String get onboardingTitle2 => 'تحكم في استهلاكك';

  @override
  String get onboardingDescription2 =>
      'راقب استهلاكك اليومي واكتشف طرق التوفير';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingCompletionError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get electricityUnderstood => 'الكهرباء، ببساطة';

  @override
  String get welcomeBack => 'مرحبًا بعودتك 👋';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get or => 'أو';

  @override
  String get newHere => 'ليس لديك حساب؟';

  @override
  String get createAccount => 'إنشاء حساب جديد';

  @override
  String get fullName => 'الاسم بالكامل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get signUpSubtitle => 'أدخل بياناتك للبدء';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get byContinuingYouAgree => 'بالمتابعة، أنت توافق على';

  @override
  String get termsAndPrivacyPolicy => 'شروط الاستخدام وسياسة الخصوصية';

  @override
  String get verifyPhoneNumber => 'تحقق من رقم هاتفك';

  @override
  String get enterCodeSentTo => 'أدخل الكود المرسل إلى';

  @override
  String resendCodeWithTimer(String time) {
    return 'إعادة إرسال الكود ($time)';
  }

  @override
  String get verify => 'تحقق';

  @override
  String get back => 'رجوع';

  @override
  String get enterCompleteOtp => 'من فضلك أدخل رمز التحقق كاملاً';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get enterPhoneToReceiveOtp =>
      'أدخل البريد الإلكتروني لاستلام رمز التحقق';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get createNewPassword => 'إنشاء كلمة مرور جديدة';

  @override
  String get enterStrongPassword => 'أدخل كلمة مرور قوية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get setPassword => 'تعيين كلمة المرور';

  @override
  String get registrationSuccess => 'تم التسجيل بنجاح!';

  @override
  String get enjoyEstehlakyFeatures =>
      'يمكنك الآن الاستمتاع بجميع مميزات استهلاكي';

  @override
  String get goToDashboard => 'الذهاب إلى لوحة التحكم';

  @override
  String get emailOrPhone => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get enterEmailPhonePassword =>
      'يرجى إدخال البريد الإلكتروني أو رقم الهاتف وكلمة المرور.';

  @override
  String get enterEmail => 'يرجى إدخال البريد الإلكتروني ';

  @override
  String get creatingAccount => 'جارٍ إنشاء الحساب...';

  @override
  String get pleaseFillAllFields => 'يرجى ملء جميع الحقول.';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get passwordResetSuccessfully => 'تم إعادة تعيين كلمة المرور بنجاح';

  @override
  String get passwordChangedSuccessfullyMessage =>
      'تم تغيير كلمة المرور بنجاح. يمكنك الآن تسجيل الدخول باستخدام كلمة المرور الجديدة.';

  @override
  String get goToLogin => 'الانتقال إلى تسجيل الدخول';
}
