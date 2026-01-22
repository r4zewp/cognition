import 'package:cloud_firestore/cloud_firestore.dart';

class DayModel {
  final DateTime date;
  final int? sleepMinutes;
  final double? hrvSdnnMs;
  final int? restingHrBpm;
  final int? steps;
  final int? activeMinutes;
  final Timestamp createdAt;
  final Timestamp updatedAt;
  final String source;
  final Map<String, bool> completeness;

  DayModel({
    required this.date,
    this.sleepMinutes,
    this.hrvSdnnMs,
    this.restingHrBpm,
    this.steps,
    this.activeMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.source = 'placeholder',
    this.completeness = const {
      'sleep': false,
      'hrv': false,
      'restingHr': false,
      'steps': false,
      'activeMinutes': false,
    },
  });

  factory DayModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return DayModel(
      date: (data['date'] as Timestamp).toDate(),
      sleepMinutes: data['sleepMinutes'],
      hrvSdnnMs: data['hrvSdnnMs'],
      restingHrBpm: data['restingHrBpm'],
      steps: data['steps'],
      activeMinutes: data['activeMinutes'],
      createdAt: data['createdAt'],
      updatedAt: data['updatedAt'],
      source: data['source'] ?? 'placeholder',
      completeness: Map<String, bool>.from(data['completeness'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'date': date,
      'sleepMinutes': sleepMinutes,
      'hrvSdnnMs': hrvSdnnMs,
      'restingHrBpm': restingHrBpm,
      'steps': steps,
      'activeMinutes': activeMinutes,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'source': source,
      'completeness': completeness,
    };
  }
}
