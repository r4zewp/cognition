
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

enum ReactionTimeTestState {
  initial,
  waiting,
  stimulus,
  result,
}

class ReactionTimeTestScreen extends StatefulWidget {
  const ReactionTimeTestScreen({Key? key}) : super(key: key);

  @override
  State<ReactionTimeTestScreen> createState() => _ReactionTimeTestScreenState();
}

class _ReactionTimeTestScreenState extends State<ReactionTimeTestScreen> {
  ReactionTimeTestState _testState = ReactionTimeTestState.initial;
  Timer? _timer;
  final int _totalTrials = 25;
  int _trialCount = 0;
  final List<int> _reactionTimes = [];
  int _falseStarts = 0;
  int _misses = 0;
  DateTime? _stimulusTime;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTest() {
    setState(() {
      _testState = ReactionTimeTestState.waiting;
      _trialCount = 0;
      _reactionTimes.clear();
      _falseStarts = 0;
      _misses = 0;
    });
    _scheduleNextTrial();
  }

  void _scheduleNextTrial() {
    if (_trialCount >= _totalTrials) {
      _showResults();
      return;
    }

    final waitTime = Duration(seconds: 2 + Random().nextInt(4));
    _timer = Timer(waitTime, () {
      setState(() {
        _testState = ReactionTimeTestState.stimulus;
        _stimulusTime = DateTime.now();
      });
      // Miss timer
      _timer = Timer(const Duration(milliseconds: 1200), () {
        if (_testState == ReactionTimeTestState.stimulus) {
          _misses++;
          _nextTrial();
        }
      });
    });
  }

  void _onTap() {
    if (_testState == ReactionTimeTestState.waiting) {
      _timer?.cancel();
      _falseStarts++;
      _nextTrial();
    } else if (_testState == ReactionTimeTestState.stimulus) {
      _timer?.cancel();
      final reactionTime = DateTime.now().difference(_stimulusTime!).inMilliseconds;
      _reactionTimes.add(reactionTime);
      _nextTrial();
    }
  }

  void _nextTrial() {
    setState(() {
      _testState = ReactionTimeTestState.waiting;
      _trialCount++;
    });
    _scheduleNextTrial();
  }

  void _showResults() {
    setState(() {
      _testState = ReactionTimeTestState.result;
    });
    _saveSession();
  }

  Future<void> _saveSession() async {
    final authRepository = Provider.of<AuthRepository>(context, listen: false);
    final firestoreRepository =
        Provider.of<FirestoreRepository>(context, listen: false);
    final loggingService = Provider.of<LoggingService>(context, listen: false);
    final user = await authRepository.signInAnonymouslyIfNeeded();

    if (user == null) {
      loggingService.log('Error: Could not get user to save session.');
      return;
    }

    _reactionTimes.sort();
    final median = _reactionTimes.isEmpty
        ? 0.0
        : _reactionTimes.length % 2 == 1
            ? _reactionTimes[_reactionTimes.length ~/ 2].toDouble()
            : (_reactionTimes[_reactionTimes.length ~/ 2 - 1] +
                    _reactionTimes[_reactionTimes.length ~/ 2]) /
                2.0;
    final p90 = _reactionTimes.isEmpty
        ? 0.0
        : _reactionTimes[(_reactionTimes.length * 0.9).floor()];
    final mean = _reactionTimes.isEmpty
        ? 0.0
        : _reactionTimes.reduce((a, b) => a + b) / _reactionTimes.length;

    final session = SessionModel(
      sessionId: const Uuid().v4(),
      type: 'rt',
      startedAt: Timestamp.now(), // This should be the actual start time
      finishedAt: Timestamp.now(),
      timezoneOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
      deviceModel: 'N/A', // Implement device info gathering
      appVersion: '1.0.0',
      raw: ReactionTimeRaw(
        reactionTimesMs: _reactionTimes,
        falseStarts: _falseStarts,
        misses: _misses,
      ).toMap(),
      summary: ReactionTimeSummary(
        rtMedianMs: median,
        rtP90Ms: p90.toDouble(),
        rtMeanMs: mean,
      ).toMap(),
      createdAt: Timestamp.now(),
    );

    try {
      await firestoreRepository.saveSession(user.uid, session);
      loggingService.log('Reaction time session saved.');
    } catch (e) {
      loggingService.log('Error saving session: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reaction Time Test'),
      ),
      body: GestureDetector(
        onTap: _onTap,
        child: Container(
          color: _getBackgroundColor(),
          child: Center(
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (_testState) {
      case ReactionTimeTestState.initial:
        return Colors.blue;
      case ReactionTimeTestState.waiting:
        return Colors.grey;
      case ReactionTimeTestState.stimulus:
        return Colors.green;
      case ReactionTimeTestState.result:
        return Colors.white;
    }
  }

  Widget _buildContent() {
    switch (_testState) {
      case ReactionTimeTestState.initial:
        return ElevatedButton(
          onPressed: _startTest,
          child: const Text('Start Test'),
        );
      case ReactionTimeTestState.waiting:
        return Text('Wait for the screen to turn green...\nTrial: $_trialCount/$_totalTrials');
      case ReactionTimeTestState.stimulus:
        return const Text('Tap Now!', style: TextStyle(fontSize: 32, color: Colors.white));
      case ReactionTimeTestState.result:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Test Complete', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 16),
            Text('Median RT: ${_reactionTimes.isEmpty ? 'N/A' : '${_reactionTimes[_reactionTimes.length ~/ 2]} ms'}'),
            Text('False Starts: $_falseStarts'),
            Text('Misses: $_misses'),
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
