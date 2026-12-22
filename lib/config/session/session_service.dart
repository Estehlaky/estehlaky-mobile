import 'dart:convert';

import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_constants.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_user_model.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SessionService {
  final SecureStorageService _secureStorage;

  String? _inMemoryToken;

  static const String _userDataKey = 'user_data';
  static const String _twoFactorEnabledKey = 'two_factor_enabled';
  static const String _accessTokenExpiresAtKey = 'access_token_expires_at';
  static const String _refreshTokenExpiresAtKey = 'refresh_token_expires_at';

  SessionService(this._secureStorage);

  // ==================== ACCESS TOKEN ====================

  Future<void> saveAccessToken({
    required String token,
    DateTime? accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
  }) async {
    if (token.trim().isEmpty) {
      throw ArgumentError('Access token cannot be empty');
    }

    await _secureStorage.save(AppConstants.storageTokenKey, token);

    _inMemoryToken = token;

    if (accessTokenExpiresAt != null) {
      await _secureStorage.save(
        _accessTokenExpiresAtKey,
        accessTokenExpiresAt.toIso8601String(),
      );
    }

    if (refreshTokenExpiresAt != null) {
      await _secureStorage.save(
        _refreshTokenExpiresAtKey,
        refreshTokenExpiresAt.toIso8601String(),
      );
    }
  }

  Future<void> updateAccessToken({
    required String token,
    DateTime? accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
  }) async {
    await saveAccessToken(
      token: token,
      accessTokenExpiresAt: accessTokenExpiresAt,
      refreshTokenExpiresAt: refreshTokenExpiresAt,
    );
  }

  Future<String> getToken() async {
    if (_inMemoryToken?.isNotEmpty == true) {
      return _inMemoryToken!;
    }

    final token = await _secureStorage.get(AppConstants.storageTokenKey);

    _inMemoryToken = token.isEmpty ? null : token;

    return token;
  }

  // ==================== TOKEN EXPIRATION ====================

  Future<DateTime?> getAccessTokenExpiresAt() async {
    final value = await _secureStorage.get(_accessTokenExpiresAtKey);

    if (value.isEmpty) return null;

    return DateTime.tryParse(value);
  }

  Future<DateTime?> getRefreshTokenExpiresAt() async {
    final value = await _secureStorage.get(_refreshTokenExpiresAtKey);

    if (value.isEmpty) return null;

    return DateTime.tryParse(value);
  }

  // ==================== USER DATA ====================

  Future<void> saveUserData({
    required String id,
    required String email,
    required String phone,
    required String fullName,
  }) async {
    final userData = {
      'id': id,
      'email': email,
      'phone': phone,
      'fullName': fullName,
    };

    await _secureStorage.save(_userDataKey, jsonEncode(userData));
  }

  Future<LoginUserModel?> getUserData() async {
    final userData = await _secureStorage.get(_userDataKey);

    if (userData.isEmpty) return null;

    final decodedData = jsonDecode(userData);

    if (decodedData is! Map<String, dynamic>) {
      return null;
    }

    return LoginUserModel.fromJson(decodedData);
  }

  // ==================== TWO FACTOR STATUS ====================

  Future<void> saveTwoFactorStatus(bool isEnabled) async {
    await _secureStorage.save(_twoFactorEnabledKey, isEnabled.toString());
  }

  Future<bool> getTwoFactorStatus() async {
    final value = await _secureStorage.get(_twoFactorEnabledKey);

    return value == 'true';
  }

  // ==================== CLEAR SESSION ====================

  Future<void> clearSession() async {
    _inMemoryToken = null;

    await _secureStorage.delete(AppConstants.storageTokenKey);
    await _secureStorage.delete(AppConstants.storageRefreshTokenKey);
    await _secureStorage.delete(_accessTokenExpiresAtKey);
    await _secureStorage.delete(_refreshTokenExpiresAtKey);
    await _secureStorage.delete(_userDataKey);
    await _secureStorage.delete(_twoFactorEnabledKey);
  }
}
