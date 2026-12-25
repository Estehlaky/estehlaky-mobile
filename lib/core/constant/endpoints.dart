abstract final class Endpoints {
  static const baseUrl = 'https://estehlaky.runasp.net';

  static const register = '/api/v1/auth/register';
  static const refreshToken = '/api/v1/auth/refresh';
  static const login = '/api/v1/auth/login';
  static const forgetPassword = '/api/v1/auth/forgot-password';
  static const resetPassword = '/api/v1/auth/reset-password';

  static const requestEmailConfirmation =
      '/api/v1/me/request-email-confirmation';
  static const verifyEmail = '/api/v1/me/verify-email';

  static const twoFactorLogin = '/api/v1/auth/login/2fa';

  static const enableTwoFactor = '/api/v1/me/2fa/enable';
  static const disableTwoFactor = '/api/v1/me/2fa/disable';

  static const getSessions = '/api/v1/me/sessions';
  static const deleteSession = '/api/v1/me/sessions/{id}';

  static const updateProfile = '/api/v1/me/profile';
  static const String logout = '/api/v1/auth/logout';

  static const String getProfile = '/api/v1/me';
  static const String changePassword = '/api/v1/auth/change-password';
}
