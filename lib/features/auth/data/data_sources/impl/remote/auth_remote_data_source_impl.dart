import 'package:estehlaky/features/auth/data/client/auth_api_client.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthApiClient apiClient;

  const AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) {
    return apiClient.login(request);
  }
}
