import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:platform/platform.dart';

import 'pages/flash_quiz_page.dart';
import 'pages/game_page.dart';
import 'pages/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  // Tasker MethodChannel
  static const MethodChannel _taskerChannel = MethodChannel(
    'com.pedomation/tasker',
  );

  // Tasker State (Preserved)
  String _status = 'Unknown';
  String _steps = '0';
  bool _isForeground = true;
  
  // Navigation State
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initPlatformState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Best-effort: if app is being disposed (killed), send stopped intent
    _sendWalkingIntent(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Track foreground/background state for toasts
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _isForeground = false;
    }

    // Only act on kill/termination path; do nothing on background
    if (state == AppLifecycleState.detached) {
      _sendWalkingIntent(false);
    }
  }

  Future<void> initPlatformState() async {
    if (!mounted) return;
  }

  void _showToast(String message) {
    if (!_isForeground) return;
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      fontSize: 12.0,
    );
  }

  // -------------------- TASKER PLUGIN METHODS (Preserved) --------------------
  
  Future<void> _sendWalkingIntent(bool isWalking) async {
    // Send Android intent
    if (const LocalPlatform().isAndroid) {
      if (isWalking) {
        try {
          await _taskerChannel.invokeMethod('triggerWalkingStartedEvent');
        } catch (e) {
          print('Error triggering walking started event: $e');
        }
      } else {
        try {
          await _taskerChannel.invokeMethod('triggerWalkingStoppedEvent');
        } catch (e) {
          print('Error triggering walking stopped event: $e');
        }
      }
    }
  }

  Future<void> _sendStepsIntent() async {
    // Send Android intent with current step count
    if (const LocalPlatform().isAndroid) {
      final stepsIntent = AndroidIntent(
        action: 'com.pedomation.STEPS_UPDATE',
        type: 'text/plain',
        arguments: <String, dynamic>{
          'android.intent.extra.TEXT': _steps,
          'steps': _steps,
        },
      );
      await stepsIntent.launch();

      _showToast('Steps intent sent: $_steps');
    }
    // Also update Tasker
    _updateTaskerData();
  }

  Future<void> _updateTaskerData() async {
    // Update Tasker with current pedometer data via Method Channel
    if (const LocalPlatform().isAndroid) {
      try {
        await _taskerChannel.invokeMethod('updatePedometerData', {
          'steps': _steps,
          'status': _status,
        });
        print('Tasker updated - Steps: $_steps, Status: $_status');
      } catch (e) {
        print('Error updating Tasker: $e');
      }
    }
  }

  // -------------------- UI --------------------

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x00000000), Color(0x00000000), Color(0x00000000)],
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: <Widget>[
            // FLASH TAB
            const FlashQuizPage(),
            // GAME TAB
            const GamePage(),
            // SETTINGS TAB
            SettingsPage(onSendSteps: _sendStepsIntent),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.flash_on),
            label: 'Flash',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.games),
            label: 'Game',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Setting',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.transparent, 
        elevation: 0,
        onTap: _onItemTapped,
      ),
    );
  }
}
