import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clean, minimal standard loading screen shown briefly before Home.
class ReachFlowSplashOverlay extends StatefulWidget {
  final Color primaryColor;
  final Color bgColor;
  final VoidCallback onFinished;

  const ReachFlowSplashOverlay({
    super.key,
    required this.primaryColor,
    required this.bgColor,
    required this.onFinished,
  });

  @override
  State<ReachFlowSplashOverlay> createState() => _ReachFlowSplashOverlayState();
}

class _ReachFlowSplashOverlayState extends State<ReachFlowSplashOverlay> {
  double _opacity = 1.0;
  Timer? _fadeTimer;
  Timer? _doneTimer;

  @override
  void initState() {
    super.initState();
    _fadeTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _opacity = 0.0);
    });
    _doneTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _fadeTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      ignoring: _opacity == 0.0,
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        child: Container(
          color: widget.bgColor,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: widget.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ReachFlow',
                style: TextStyle(
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: isDark ? Colors.white : const Color(0xFF181826),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: widget.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
