
import 'package:material_ui/material_ui.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../Services/auth_service.dart';
import '../theme/app_colors.dart';
import 'admin/menu.dart';
import 'client/menu.dart';
import 'login.dart';


class LoadingScreen extends StatefulWidget {
  final Future<bool> Function()? internetCheck;

  LoadingScreen({
    super.key,
    this.internetCheck,
  });

  @override
  State<LoadingScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _loadingController;
  bool _isCheckingInternet = true;
  bool _hasInternet = false;
  String? _connectionError;

  @override
  void initState() {
    super.initState();

    _loadingController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );

    _checkInternet(isInitial: true);
  }

  Future<void> _checkInternet({bool isInitial = false}) async {
    if (_isCheckingInternet && !isInitial) return;

    if (!isInitial) {
      setState(() {
        _isCheckingInternet = true;
        _hasInternet = false;
        _connectionError = null;
      });
    }

    final loadingAnimation = _loadingController.forward(from: 0);

    try {
      final checkInternet = widget.internetCheck;
      final hasInternet = checkInternet == null
          ? await InternetConnection().hasInternetAccess
          : await checkInternet();

      if (!mounted) return;

      setState(() {
        _isCheckingInternet = false;
        _hasInternet = hasInternet;
      });

      if (!hasInternet) {
        _loadingController.stop();
        return;
      }

      await loadingAnimation;
      if (!mounted) return;

      final user = await AuthService.getUser(refresh: true);
      final role = AuthService.roleFrom(user == null ? null : {'user': user});
      final name = AuthService.displayNameFrom(user == null ? null : {'user': user}) ?? 'there';
      if (!mounted) return;

      if (user != null && role != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => role == 'client'
                ? MenuScreen(displayName: name)
                : AdminMenuScreen(displayName: name),
          ),
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      _loadingController.stop();
      setState(() {
        _isCheckingInternet = false;
        _hasInternet = false;
        _connectionError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

          final logoWidth = (screenWidth * 0.58).clamp(190.0, 280.0);
          final logoHeight = logoWidth * 0.83;
          final barWidth = screenWidth * 0.65;

          return SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Column(
              children: [
                Spacer(flex: 3),

                // Construction wireframe logo
                SizedBox(
                  height: logoHeight,
                  width: logoWidth,
                  child: CustomPaint(
                    painter: ConstructionLogoPainter(colors),
                  ),
                ),

                SizedBox(height: screenHeight * 0.035),

                // App name
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: (screenWidth * 0.09).clamp(30.0, 40.0),
                      fontWeight: FontWeight.w400,
                      letterSpacing: -1,
                    ),
                    children: [
                      TextSpan(
                        text: 'DND Build',
                        style: TextStyle(color: colors.text),
                      ),
                      TextSpan(
                        text: 'AI',
                        style: TextStyle(
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'DND CONSTRUCTION AND SERVICES',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 10,
                    letterSpacing: 2.2,
                  ),
                ),

                SizedBox(height: screenHeight * 0.035),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'AI-Powered Construction Management',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: (screenWidth * 0.037).clamp(13.0, 17.0),
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.045),

                // Responsive animated loading bar
                AnimatedBuilder(
                  animation: _loadingController,
                  builder: (context, child) {
                    return SizedBox(
                      width: barWidth,
                      height: 5,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: colors.surfaceLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: _loadingController.value,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: 20),

                if (_isCheckingInternet)
                  Text(
                    'Checking internet connection...',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12,
                    ),
                  )
                else if (_hasInternet)
                  Text(
                    'Internet connected. Opening login...',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12,
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () => _checkInternet(),
                    child: Text(
                      _connectionError == null
                          ? 'No internet connection. Tap to retry.'
                          : 'Could not check internet: $_connectionError. Tap to retry.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),

                Spacer(flex: 3),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'BUILT FOR DND. DESIGNED AROUND YOU.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 10,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),

                SizedBox(height: 20),
              ],
            ),
          );
          },
        ),
      ),
    );
  }
}

// 3D Construction Wireframe
class ConstructionLogoPainter extends CustomPainter {
  final AppPalette colors;

  const ConstructionLogoPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colors.textSecondary
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final cyanPaint = Paint()
      ..color = colors.primary
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.50, size.height * 0.03)
      ..lineTo(size.width * 0.06, size.height * 0.25)
      ..lineTo(size.width * 0.06, size.height * 0.83)
      ..lineTo(size.width * 0.50, size.height * 0.99)
      ..lineTo(size.width * 0.94, size.height * 0.83)
      ..lineTo(size.width * 0.94, size.height * 0.25)
      ..close();

    canvas.drawPath(path, paint);

    canvas.drawLine(
      Offset(size.width * 0.50, size.height * 0.03),
      Offset(size.width * 0.50, size.height * 0.62),
      paint,
    );

    canvas.drawLine(
      Offset(size.width * 0.06, size.height * 0.83),
      Offset(size.width * 0.50, size.height * 0.62),
      paint,
    );

    canvas.drawLine(
      Offset(size.width * 0.94, size.height * 0.83),
      Offset(size.width * 0.50, size.height * 0.62),
      paint,
    );

    // Door / construction opening
    final door = Path()
      ..moveTo(size.width * 0.15, size.height * 0.70)
      ..lineTo(size.width * 0.15, size.height * 0.44)
      ..lineTo(size.width * 0.36, size.height * 0.34)
      ..lineTo(size.width * 0.36, size.height * 0.59);

    canvas.drawPath(door, paint);

    // 360-degree cyan circular outline
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.50, size.height * 0.72),
        width: size.width * 0.92,
        height: size.height * 0.26,
      ),
      cyanPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ConstructionLogoPainter oldDelegate) {
    return colors.primary != oldDelegate.colors.primary ||
        colors.textSecondary != oldDelegate.colors.textSecondary;
  }
}
