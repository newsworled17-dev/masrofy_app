import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class AppVoiceCaptureButton extends StatefulWidget {
  const AppVoiceCaptureButton({
    this.isRecording = false,
    this.onPressed,
    super.key,
  });

  final bool isRecording;
  final VoidCallback? onPressed;

  @override
  State<AppVoiceCaptureButton> createState() => _AppVoiceCaptureButtonState();
}

class _AppVoiceCaptureButtonState extends State<AppVoiceCaptureButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.emphasis)
      ..repeat(reverse: true);
    _scale =
        Tween<double>(
          begin: AppMotion.voiceScaleMin,
          end: AppMotion.voiceScaleMax,
        ).animate(
          CurvedAnimation(parent: _controller, curve: AppMotion.emphasisCurve),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'تسجيل مصروف بالصوت',
      child: ScaleTransition(
        scale: widget.isRecording ? _scale : const AlwaysStoppedAnimation(1),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            child: Ink(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x337EF0C5),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
                gradient: const RadialGradient(
                  colors: [Color(0xFF173753), AppColors.surface],
                ),
              ),
              child: const Icon(
                Icons.mic_rounded,
                color: AppColors.primary,
                size: 30,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
