import 'package:flutter/material.dart';
import '../services/voice_service.dart';
import 'voice_fab.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showVoiceFAB;
  final Function(String)? onVoiceResult;
  final bool resizeToAvoidBottomInset;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.leading,
    this.showVoiceFAB = true,
    this.onVoiceResult,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final voiceService = VoiceService();
    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: AppBar(
        title: Text(title, semanticsLabel: title),
        leading: leading,
        actions: actions,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      body: body,
      floatingActionButton: showVoiceFAB
          ? VoiceFAB(voiceService: voiceService, onResult: onVoiceResult)
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
