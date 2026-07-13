import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user_model.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/services/user_repository.dart';

// Trạng thái của Auth
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({UserModel? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final UserRepository _userRepository;

  AuthController(this._userRepository) : super(AuthState()) {
    _init();
  }

  // Kiểm tra xem có session cũ không
  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    final user = await _userRepository.getCurrentUser();
    state = state.copyWith(user: user, isLoading: false);
  }

  // Đăng ký
  Future<bool> register(String username, String password, {String? email, String? avatarPath}) async {
    state = state.copyWith(isLoading: true, error: null);
    final user = await _userRepository.register(username, password, email: email, avatarPath: avatarPath);
    
    if (user != null) {
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Tên đăng nhập đã tồn tại hoặc có lỗi xảy ra');
      return false;
    }
  }

  // Đăng nhập
  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final user = await _userRepository.login(username, password);
    
    if (user != null) {
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Invalid username or password');
      return false;
    }
  }

  // Đăng nhập Google giả lập
  Future<bool> loginWithGoogle({required String email, required String displayName, required String avatarUrl}) async {
    state = state.copyWith(isLoading: true, error: null);
    
    // Giả lập độ trễ tải mạng cho chuyên nghiệp (1.5 giây)
    await Future.delayed(const Duration(milliseconds: 1500));
    
    final user = await _userRepository.loginWithGoogle(email, displayName, avatarUrl);
    
    if (user != null) {
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Đăng nhập Google thất bại');
      return false;
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    await _userRepository.logout();
    state = AuthState();
  }

  // Cập nhật thông tin hồ sơ
  Future<bool> updateProfile({String? username, String? email, String? avatarPath}) async {
    if (state.user == null) return false;

    final updatedUser = UserModel(
      id: state.user!.id,
      username: username ?? state.user!.username,
      password: state.user!.password,
      email: email ?? state.user!.email,
      avatar: avatarPath ?? state.user!.avatar,
      createdAt: state.user!.createdAt,
    );

    state = state.copyWith(isLoading: true, error: null);
    final success = await _userRepository.updateUser(updatedUser);
    
    if (success) {
      state = state.copyWith(user: updatedUser, isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Cập nhật thông tin thất bại');
      return false;
    }
  }

  // Đổi mật khẩu
  Future<String?> changePassword(String oldPassword, String newPassword) async {
    if (state.user == null) return 'Bạn chưa đăng nhập';
    
    state = state.copyWith(isLoading: true, error: null);
    final error = await _userRepository.changePassword(state.user!.id!, oldPassword, newPassword);
    
    if (error == null) {
      // Cập nhật lại user trong state với mật khẩu mới
      final updatedUser = UserModel(
        id: state.user!.id,
        username: state.user!.username,
        password: newPassword,
        email: state.user!.email,
        avatar: state.user!.avatar,
        createdAt: state.user!.createdAt,
      );
      state = state.copyWith(user: updatedUser, isLoading: false);
    } else {
      state = state.copyWith(isLoading: false, error: error);
    }
    
    return error;
  }

  // Đặt lại mật khẩu (Quên mật khẩu)
  Future<bool> resetPassword(String email, String newPassword) async {
    state = state.copyWith(isLoading: true, error: null);
    final success = await _userRepository.resetPasswordByEmail(email, newPassword);
    
    if (success) {
      state = state.copyWith(isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: 'Không tìm thấy tài khoản với email này');
      return false;
    }
  }
}

// Provider cho AuthController
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return AuthController(userRepository);
});
