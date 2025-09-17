// repository/auth_repository.dart
import '../core/api_client.dart';

class AuthRepository {
  Future<String> login(String username, String password) async {
    final api = ApiClient();
    final response = await api.post("Login", {
      "username": username,
      "password": password,
    });
    return response["token"];
  }
}
