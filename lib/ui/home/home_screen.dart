
import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/session_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/firestore_repository.dart';
import '../../services/logging_service.dart';
import '../go_no_go/go_no_go_test_screen.dart';
import '../reaction_time/reaction_time_test_screen.dart';
import '../widgets/debug_log_panel.dart';
import 'package:intl/intl.dart';
import '../../models/day_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _uid;
  String _lastSyncStatus = 'Not synced yet';
  SessionModel? _lastRtSession;
  SessionModel? _lastGoNoGoSession;

  @override
  void initState() {
    super.initState();
    _signIn();
  }

  Future<void> _signIn() async {
    final authRepository = Provider.of<AuthRepository>(context, listen: false);
    final loggingService = Provider.of<LoggingService>(context, listen: false);
    try {
      final user = await authRepository.signInAnonymouslyIfNeeded();
      if (user != null) {
        setState(() {
          _uid = user.uid;
        });
        loggingService.log('Signed in with UID: ${_uid!.substring(0, 6)}');
        _fetchLastSessions();
      } else {
        loggingService.log('Error: Could not sign in.');
      }
    } catch (e) {
      loggingService.log('Error signing in: $e');
    }
  }

  Future<void> _fetchLastSessions() async {
    if (_uid == null) return;
    final firestoreRepository =
        Provider.of<FirestoreRepository>(context, listen: false);
    final loggingService = Provider.of<LoggingService>(context, listen: false);
    try {
      final rtSession = await firestoreRepository.fetchLastSessionByType(
          _uid!, 'rt');
      final goNoGoSession = await firestoreRepository.fetchLastSessionByType(
          _uid!, 'gonogo');
      setState(() {
        _lastRtSession = rtSession;
        _lastGoNoGoSession = goNoGoSession;
      });
      loggingService.log('Fetched last sessions.');
    } catch (e) {
      loggingService.log('Error fetching last sessions: $e');
    }
  }

  Future<void> _syncLast7Days() async {
    if (_uid == null) return;
    final firestoreRepository =
        Provider.of<FirestoreRepository>(context, listen: false);
    final loggingService = Provider.of<LoggingService>(context, listen: false);
    try {
      for (int i = 0; i < 7; i++) {
        final date = DateTime.now().subtract(Duration(days: i));
        final dayRecord = DayModel(
          date: date,
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
        );
        await firestoreRepository.upsertDayRecord(_uid!, dayRecord);
      }
      setState(() {
        _lastSyncStatus = 'Synced at ${DateTime.now().toIso8601String()}';
      });
      loggingService.log('Synced last 7 days.');
    } catch (e) {
      loggingService.log('Error syncing last 7 days: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cognitive Readiness'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Auth Status: ${_uid != null ? 'Signed In (UID: ${_uid!.substring(0, 6)}...)' : 'Not Signed In'}'),
                    const SizedBox(height: 8),
                    Text('Last Sync: $_lastSyncStatus'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last Session Summaries',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                        'Reaction Time: ${_lastRtSession?.summary['rtMedianMs'] ?? 'N/A'} ms (median)'),
                    Text(
                        'Go/No-Go: ${_lastGoNoGoSession?.summary['goNoGoAccuracy'] != null ? '${(_lastGoNoGoSession!.summary['goNoGoAccuracy'] * 100).toStringAsFixed(1)}%' : 'N/A'} accuracy'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ReactionTimeTestScreen()),
                ).then((_) => _fetchLastSessions());
              },
              child: const Text('Run Reaction Time Test'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const GoNoGoTestScreen()),
                ).then((_) => _fetchLastSessions());
              },
              child: const Text('Run Go/No-Go Test'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _syncLast7Days,
              child: const Text('Sync Last 7 Days'),
            ),
            const Spacer(),
            const DebugLogPanel(),
          ],
        ),
      ),
    );
  }
}
