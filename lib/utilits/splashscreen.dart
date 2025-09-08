import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uangly/screen/home_page.dart';
import 'package:uangly/screen/login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _radiusAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _radiusAnimation = Tween<double>(begin: 20, end: 1000).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutCirc,
      ),
    );

    _colorAnimation = ColorTween(
      begin: Colors.cyanAccent.shade700,
      end: const Color(0xFF1A237E),
    ).animate(_controller);

    _controller.forward();

    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        final session = Supabase.instance.client.auth.currentSession;

        if (!mounted) return;

        if (session != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2D),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              Container(color: const Color(0xFF1E1E2D)),
              Positioned(
                left: size.width / 2 -
                    (_radiusAnimation.value * _controller.value),
                top: size.height / 2 -
                    (_radiusAnimation.value * _controller.value),
                child: Container(
                  width: _radiusAnimation.value * 2 * _controller.value,
                  height: _radiusAnimation.value * 2 * _controller.value,
                  decoration: BoxDecoration(
                    color: _colorAnimation.value,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              if (_controller.value > 0.7)
                Center(
                  child: Opacity(
                    opacity: (_controller.value - 0.7) * 3.3,
                    child: Text(
                      'Uangly',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
