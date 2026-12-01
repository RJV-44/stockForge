import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/services/storage_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final StorageService storageService;
  User? _currentUser;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    StorageService? storageService,
  }) : storageService = storageService ?? PersistentStorageService();

  @override
  Future<User> login(String email, String password) async {
    final userModel = await remoteDataSource.login(email, password);
    _currentUser = userModel;
    await storageService.setString('auth_user_id', userModel.id);
    await storageService.setString('auth_user_email', userModel.email);
    await SecureStorageService().write('firebase_user_uid', userModel.id);
    return userModel;
  }

  @override
  Future<void> logout() async {
    await remoteDataSource.logout();
    _currentUser = null;
    await storageService.remove('auth_user_id');
    await storageService.remove('auth_user_email');
    await SecureStorageService().delete('firebase_user_uid');
  }

  @override
  Future<void> forgotPassword(String email) async {
    await remoteDataSource.forgotPassword(email);
  }

  @override
  Future<void> resetPassword(String token, String newPassword) async {
    await remoteDataSource.resetPassword(token, newPassword);
  }

  @override
  Future<User?> getCurrentUser() async {
    return _currentUser;
  }
}
