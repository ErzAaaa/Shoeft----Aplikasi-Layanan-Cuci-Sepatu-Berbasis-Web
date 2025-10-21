import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import 'home_page.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool rememberMe = false;
  bool _isPasswordHidden = true;

  void _handleLogin(BuildContext context, AuthState state) {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi semua kolom terlebih dahulu!')),
      );
      return;
    }
    context.read<AuthCubit>().login(
          usernameController.text.trim(),
          passwordController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.isLoggedIn) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(username: usernameController.text),
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: isMobile
              ? _buildMobileLayout(context, state)
              : _buildDesktopLayout(context, state),
        );
      },
    );
  }

  // 🔹 DESKTOP LAYOUT
  Widget _buildDesktopLayout(BuildContext context, AuthState state) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Image.asset(
            'assets/image/login_side.png',
            fit: BoxFit.cover,
            height: double.infinity,
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 50),
            child: Center(
              child: SingleChildScrollView(
                child: _buildLoginForm(context, state),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 🔹 MOBILE LAYOUT
  Widget _buildMobileLayout(BuildContext context, AuthState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/image/login_side.png', height: 150),
          const SizedBox(height: 30),
          _buildLoginForm(context, state),
        ],
      ),
    );
  }

  // 🔹 FORM LOGIN
  Widget _buildLoginForm(BuildContext context, AuthState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Login",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "Masuk untuk melanjutkan ke akun Anda",
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 40),

        // Username
        TextField(
          controller: usernameController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: "Username",
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 20),

        // Password
        TextField(
          controller: passwordController,
          obscureText: _isPasswordHidden,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleLogin(context, state), // 🔹 Tekan Enter untuk login
          decoration: InputDecoration(
            labelText: "Password",
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(borderSide: BorderSide.none),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordHidden ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey,
              ),
              onPressed: () =>
                  setState(() => _isPasswordHidden = !_isPasswordHidden),
            ),
          ),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Checkbox(
              value: rememberMe,
              onChanged: (v) => setState(() => rememberMe = v!),
              activeColor: const Color(0xFFFE951D),
            ),
            const Text("Remember me"),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 20),

        // Tombol Login
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: state.isLoading ? null : () => _handleLogin(context, state),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFE951D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: state.isLoading
                ? const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  )
                : const Text(
                    "Login",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Belum punya akun? "),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupPage()),
              ),
              child: const Text(
                "Sign Up",
                style: TextStyle(
                  color: Color(0xFF1E3A8A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
