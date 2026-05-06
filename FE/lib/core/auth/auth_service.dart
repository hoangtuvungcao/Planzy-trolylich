import '../network/api_client.dart';
import '../network/api_exception.dart';
import 'auth_user.dart';
import 'session_controller.dart';

class AuthService {
  final ApiClient apiClient;
  final SessionController sessionController;

  AuthService({
    required this.apiClient,
    required this.sessionController,
  });

  Future<void> restoreSession() async {
    if (!sessionController.isAuthenticated) return;

    try {
      await fetchCurrentUser();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await sessionController.clearSession();
      }
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final payload = await apiClient.post(
      '/login',
      authenticated: false,
      body: {
        'email': email,
        'password': password,
        'deviceName': 'flutter-client',
      },
    );

    await _persistAuthPayload(payload);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final payload = await apiClient.post(
      '/register',
      authenticated: false,
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'deviceName': 'flutter-client',
      },
    );

    await _persistAuthPayload(payload);
  }

  Future<AuthUser> fetchCurrentUser() async {
    final payload = await apiClient.get('/me');
    final user = AuthUser.fromJson(
      Map<String, dynamic>.from(payload['user'] as Map),
    );
    await sessionController.updateUser(user);
    return user;
  }

  Future<AuthUser> updateProfile({
    required String name,
    required String email,
    String? currentPassword,
    String? newPassword,
    String? passwordConfirmation,
  }) async {
    final payload = await apiClient.put(
      '/me',
      body: {
        'name': name,
        'email': email,
        'currentPassword': currentPassword,
        'password': newPassword,
        'password_confirmation': passwordConfirmation,
      }..removeWhere((key, value) => value == null || value == ''),
    );

    final user = AuthUser.fromJson(
      Map<String, dynamic>.from(payload['user'] as Map),
    );
    await sessionController.updateUser(user);
    return user;
  }

  Future<void> logout() async {
    try {
      if (sessionController.isAuthenticated) {
        await apiClient.post('/logout');
      }
    } catch (_) {
      // Ignore remote logout errors and clear local session.
    }

    await sessionController.clearSession();
  }

  Future<void> _persistAuthPayload(dynamic payload) async {
    final data = Map<String, dynamic>.from(payload as Map);
    final token = data['token'] as String?;
    final rawUser = data['user'];

    if (token == null || rawUser is! Map) {
      throw const ApiException('Laravel API trả về dữ liệu đăng nhập không hợp lệ.');
    }

    await sessionController.saveSession(
      token: token,
      user: AuthUser.fromJson(Map<String, dynamic>.from(rawUser)),
    );
  }
}
