import 'package:material_ui/material_ui.dart';

import 'admin/menu.dart';
import '../theme/app_colors.dart';
import './client/menu.dart';
import 'register.dart';
import '../Services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _isLoggingIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.043,
                    28,
                    screenWidth * 0.043,
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 12),

                      // Company name - Top
                      Text(
                        'DND CONSTRUCTION AND SERVICES',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.of(context).textSecondary,
                          fontSize: 9,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      SizedBox(height: 44),

                      // Construction Logo
                      Center(
                        child: Image.asset(
                          'assets/images/icon.png',
                          width: screenWidth * 0.36,
                          height: screenWidth * 0.36,
                          fit: BoxFit.contain,
                        ),
                      ),

                      SizedBox(height: 12),

                      // DND BuildAI
                      Center(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.8,
                            ),
                            children: [
                              TextSpan(
                                text: 'DND Build',
                                style: TextStyle(
                                  color: AppColors.of(context).text,
                                ),
                              ),
                              TextSpan(
                                text: 'AI',
                                style: TextStyle(
                                  color: AppColors.of(context).primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 7),

                      // Company subtitle
                      Text(
                        'DND CONSTRUCTION AND SERVICES',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.of(context).textSecondary,
                          fontSize: 9,
                          letterSpacing: 1.7,
                        ),
                      ),

                      SizedBox(height: 16),

                      // Tagline
                      Text(
                        'Your space. Your project. All in one place.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.of(context).textSecondary,
                          fontSize: 12,
                        ),
                      ),

                      SizedBox(height: 40),

                      // Email label
                      Text(
                        'Email address',
                        style: TextStyle(
                          color: AppColors.of(context).text,
                          fontSize: 11,
                        ),
                      ),

                      SizedBox(height: 7),

                      // Email field
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: TextStyle(
                          color: AppColors.of(context).text,
                          fontSize: 13,
                        ),
                        decoration: _inputDecoration(
                          hint: 'Email',
                          icon: Icons.mail_outline,
                        ),
                      ),

                      SizedBox(height: 16),

                      // Password label
                      Text(
                        'Password',
                        style: TextStyle(
                          color: AppColors.of(context).text,
                          fontSize: 11,
                        ),
                      ),

                      SizedBox(height: 7),

                      // Password field
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        style: TextStyle(
                          color: AppColors.of(context).text,
                          fontSize: 13,
                        ),
                        decoration: _inputDecoration(
                          hint: 'Password',
                          icon: _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          onIconPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),

                      SizedBox(height: 12),

                      // Remember me / Forgot password
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _rememberMe,
                              activeColor: AppColors.of(context).primary,
                              checkColor: Colors.black,
                              side: BorderSide(
                                color: AppColors.of(context).primary,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                            ),
                          ),

                          SizedBox(width: 5),

                          Text(
                            'Remember me',
                            style: TextStyle(
                              color: AppColors.of(context).textSecondary,
                              fontSize: 11,
                            ),
                          ),

                          Spacer(),

                          TextButton(
                            onPressed: () {
                              _showMessage(
                                'Forgot password feature coming soon.',
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Forgot password?',
                              style: TextStyle(
                                color: AppColors.of(context).primary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 18),

                      // Sign in button
                      SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _isLoggingIn ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.of(context).primary,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          child: _isLoggingIn
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.arrow_forward, size: 19),
                                    SizedBox(width: 10),
                                    Text(
                                      'Sign in',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      SizedBox(height: 22),

                      // Registration link
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            Text(
                              'New to DND? ',
                              style: TextStyle(
                                color: AppColors.of(context).textSecondary,
                                fontSize: 11,
                              ),
                            ),

                            GestureDetector(
                              onTap: () async {
                                final message = await Navigator.push<String>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegistrationScreen(),
                                  ),
                                );

                                if (message != null && mounted) {
                                  _showMessage(message);
                                }
                              },
                              child: Text(
                                'Create a client account',
                                style: TextStyle(
                                  color: AppColors.of(context).text,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Reusable text field decoration
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    VoidCallback? onIconPressed,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.of(context).textSecondary,
        fontSize: 13,
      ),
      filled: true,
      fillColor: AppColors.of(context).surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      suffixIcon: IconButton(
        onPressed: onIconPressed,
        icon: Icon(icon, color: AppColors.of(context).textSecondary, size: 19),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: AppColors.of(context).border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(
          color: AppColors.of(context).primary,
          width: 1.2,
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_isLoggingIn) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showMessage('Enter your email address and password.');
      return;
    }

    setState(() {
      _isLoggingIn = true;
    });

    try {
      final result = await AuthService.login(email: email, password: password);

      if (!mounted) return;

      if (result['success'] == true) {
        final role = (result['role'] as String?) ?? AuthService.roleFrom(result['data']);
        if (role == null) {
          _showMessage('Login response did not include a valid user role.');
          return;
        }
        final displayName = (result['displayName'] as String?) ?? 'there';

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => role == 'client'
                ? MenuScreen(displayName: displayName)
                : AdminMenuScreen(displayName: displayName),
          ),
        );
      } else {
        _showMessage(
          result['message'] as String? ?? 'Login failed. Please try again.',
        );
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage('Unable to sign in: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
        });
      }
    }
  }
}
