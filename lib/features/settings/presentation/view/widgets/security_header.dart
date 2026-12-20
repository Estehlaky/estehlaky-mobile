import 'package:flutter/material.dart';

class SecurityHeader extends StatelessWidget {
  const SecurityHeader({super.key});

  static const Color primaryDarkBlue = Color(0xFF063783);
  static const Color primaryMidBlue = Color(0xFF0B4A9C);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 245,
      width: double.infinity,
      child: Stack(
        children: [
          ClipPath(
            clipper: _SecondaryWaveClipper(),
            child: Container(
              height: 245,

              color: colors.primary.withValues(alpha: .55),
            ),
          ),
          ClipPath(
            clipper: _PrimaryHeaderClipper(),
            child: Container(
              height: 235,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryDarkBlue, primaryMidBlue],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    top: -6,
                    child: Icon(
                      Icons.shield_outlined,
                      size: 175,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  Positioned(
                    right: 45,
                    top: 52,
                    child: Icon(
                      Icons.lock_outline,
                      size: 52,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () => Navigator.maybePop(context),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const Expanded(
                                child: Center(child: HeaderShieldLogo()),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Security & Privacy',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Keep your account safe and customize your app',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .88),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 34);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height + 24,
      size.width,
      size.height - 34,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class HeaderShieldLogo extends StatelessWidget {
  const HeaderShieldLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 70,
      height: 76,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield_outlined, color: Colors.white, size: 70),
          Icon(Icons.lock_rounded, color: Colors.white, size: 32),
        ],
      ),
    );
  }
}

class _SecondaryWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 16);

    path.quadraticBezierTo(
      size.width * 0.35,
      size.height + 8,
      size.width,
      size.height - 30,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
