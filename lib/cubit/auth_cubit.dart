import 'package:flutter_bloc/flutter_bloc.dart';

// AuthState
class AuthState {
  final bool isLoggedIn;
  final String? errorMessage;
  final bool isLoading; // TAMBAHAN BARU

  AuthState({
    this.isLoggedIn = false,
    this.errorMessage,
    this.isLoading = false, // TAMBAHAN BARU
  });
}

// AuthCubit
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthState());

  void login(String username, String password) {
    // Set loading jadi true
    emit(AuthState(isLoading: true));

    // Simulasi delay (kalau pakai API, ganti dengan actual API call)
    Future.delayed(const Duration(seconds: 1), () {
      // Validasi login (sesuaikan dengan logic Anda)
      if (username == 'dipo' && password == '123') {
        emit(AuthState(isLoggedIn: true, isLoading: false));
      } else {
        emit(AuthState(
          errorMessage: 'Username atau password salah',
          isLoading: false,
        ));
      }
    });
  }

  void logout() {
    emit(AuthState());
  }

  void register(String username, String email, String password) {
    // Set loading state
    emit(AuthState(isLoading: true));

    // Simulate registration delay (replace with actual API call in production)
    Future.delayed(const Duration(seconds: 1), () {
      // Add your registration logic here
      // For now, we'll simulate a successful registration
      emit(AuthState(isLoggedIn: true, isLoading: false));
    });
  }
}