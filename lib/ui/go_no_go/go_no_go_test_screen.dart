
import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../models/session_model.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/firestore_repository.dart';
import '../../../services/logging_service.dart';

enum GoNoGoTestState {
  initial,
  stimulus,
  interTrial,
  result,
}

class GoNoGoTestScreen extends StatefulWidget {
  const GoNoGoTestScreen({Key? key}) : super(key: key);

  @override
  State<GoNoGoTestScreen> createState() => _GoNoGoTestScreenState();
}

class _GoNoGoTestScreenState extends State<GoNoGoTestScreen> {
  GoNoGoTestState _testState = GoNoGoTestState.initial;
  Timer? _timer;
  final int _totalTrials = 120;
  final int _goTrials = 96; // 80% of 120
  int _trialCount = 0;
  final List<Map<String, dynamic>> _trials = [];
  String _currentStimulus = '';
  bool _responded = false;
  DateTime? _stimulusTime;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTest() {
    setState(() {
      _testState = GoNoGoTestState.interTrial;
      _trialCount = 0;
      _trials.clear();
    });
    _scheduleNextTrial();
  }

  void _scheduleNextTrial() {
    if (_trialCount >= _totalTrials) {
      _showResults();
      return;
    }

    final isGo = _trialCount < _goTrials; // Simplified distribution for now
    _currentStimulus = isGo ? 'Go' : 'NoGo';
    _responded = false;

    final iti = Duration(milliseconds: 700 + Random().nextInt(401) - 200);
    _timer = Timer(iti, () {
      setState(() {
        _testState = GoNoGoTestState.stimulus;
        _stimulusTime = DateTime.now();
      });

      // Response window timer
      _timer = Timer(const Duration(milliseconds: 800), () {
        if (_testState == GoNoGoTestState.stimulus) {
          _recordTrial(responded: false);
          _nextTrial();
        }
      });
    });
  }

  void _onTap() {
    if (_testState == GoNoGoTestState.stimulus && !_responded) {
      _responded = true;
      _timer?.cancel();
      _recordTrial(responded: true);
      _nextTrial();
    }
  }

  void _recordTrial({required bool responded}) {
    final rt = responded ? DateTime.now().difference(_stimulusTime!).inMilliseconds : null;
    final correct = (responded && _currentStimulus == 'Go') || (!responded && _currentStimulus == 'NoGo');
    _trials.add({
      't': _trialCount,
      'stimulus': _currentStimulus,
      'responded': responded,
      'correct': correct,
      'rtMs': rt,
    });
  }

  void _nextTrial() {
    setState(() {
      _testState = GoNoGoTestState.interTrial;
      _trialCount++;
    });
    _scheduleNextTrial();
  }

  void _showResults() {
    setState(() {
      _testState = GoNoGoTestState.result;
    });
    _saveSession();
  }

  Future<void> _saveSession() async {
    final authRepository = Provider.of<AuthRepository>(context, listen: false);
    final firestoreRepository = Provider.of<FirestoreRepository>(context, listen: false);
    final loggingService = Provider.of<LoggingService>(context, listen: false);
    final user = await authRepository.signInAnonymouslyIfNeeded();

    if (user == null) {
      loggingService.log('Error: Could not get user to save session.');
      return;
    }

    final commissionErrors = _trials.where((t) => t['stimulus'] == 'NoGo' && t['responded']).length;
    final omissionErrors = _trials.where((t) => t['stimulus'] == 'Go' && !t['responded']).length;
    final accuracy = _trials.where((t) => t['correct']).length / _totalTrials;
    final goRts = _trials
        .where((t) => t['stimulus'] == 'Go' && t['responded'])
        .map<int>((t) => t['rtMs'])
        .toList();
    goRts.sort();
    final medianGoRt = goRts.isEmpty
        ? 0.0
        : goRts.length % 2 == 1
            ? goRts[goRts.length ~/ 2].toDouble()
            : (goRts[goRts.length ~/ 2 - 1] + goRts[goRts.length ~/ 2]) / 2.0;

    final session = SessionModel(
      sessionId: const Uuid().v4(),
      type: 'gonogo',
      startedAt: Timestamp.now(), // This should be the actual start time
      finishedAt: Timestamp.now(),
      timezoneOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
      deviceModel: 'N/A', // Implement device info gathering
      appVersion: '1.0.0',
      raw: GoNoGoRaw(trials: _trials).toMap(),
      summary: GoNoGoSummary(
        goNoGoCommissionErrors: commissionErrors,
        goNoGoOmissionErrors: omissionErrors,
        goNoGoAccuracy: accuracy,
        goNoGoMedianGoRtMs: medianGoRt,
      ).toMap(),
      createdAt: Timestamp.now(),
    );

    try {
      await firestoreRepository.saveSession(user.uid, session);
      loggingService.log('Go/No-Go session saved.');
    } catch (e) {
      loggingService.log('Error saving session: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Go/No-Go Test'),
      ),
      body: GestureDetector(
        onTap: _onTap,
        child: Container(
          color: Colors.white,
          child: Center(
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_testState) {
      case GoNoGoTestState.initial:
        return ElevatedButton(
          onPressed: _startTest,
          child: const Text('Start Test'),
        );
      case GoNoGoTestState.interTrial:
        return Text('Get ready...\nTrial: $_trialCount/$_totalTrials');
      case GoNoGoTestState.stimulus:
        return Text(_currentStimulus, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold));
      case GoNoGoTestState.result:
         final commissionErrors = _trials.where((t) => t['stimulus'] == 'NoGo' && t['responded']).length;
         final omissionErrors = _trials.where((t) => t['stimulus'] == 'Go' && !t['responded']).length;
         final accuracy = _trials.where((t) => t['correct']).length / _totalTrials;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Test Complete', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 16),
            Text('Accuracy: ${(accuracy * 100).toStringAsFixed(1)}%'),
            Text('Commission Errors: $commissionErrors'),
            Text('Omission Errors: $omissionErrors'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
    }
  }
}
