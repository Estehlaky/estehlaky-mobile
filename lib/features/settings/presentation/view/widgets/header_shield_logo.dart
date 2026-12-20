import 'package:flutter/material.dart';

class HeaderShieldLogo extends StatelessWidget {
  const HeaderShieldLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 97,
      height: 89,
      child: Stack(
        alignment: Alignment.center,
        children: const [
          Icon(Icons.shield_outlined, color: Colors.white, size: 100),
          Icon(Icons.lock_rounded, color: Colors.white, size: 40),
        ],
      ),
    );
  }
}
