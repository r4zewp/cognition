
import 'package:cloud_firestore/cloud_firestore.dart';

class SessionModel {
  final String sessionId;
  final String type;
  final Timestamp startedAt;
  final Timestamp finishedAt;
  final int timezoneOffsetMinutes;
  final String deviceModel;
  final String appVersion;
  final Map<String, dynamic> raw;
  final Map<String, dynamic> summary;
  final Timestamp createdAt;

  SessionModel({
    required this.sessionId,
    required this.type,
    required this.startedAt,
    required this.finishedAt,
    required this.timezoneOffsetMinutes,
    required this.deviceModel,
    required this.appVersion,
    required this.raw,
    required this.summary,
    required this.createdAt,
  });

  factory SessionModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return SessionModel(
      sessionId: data['sessionId'],
      type: data['type'],
      startedAt: data['startedAt'],
      finishedAt: data['finishedAt'],
      timezoneOffsetMinutes: data['timezoneOffsetMinutes'],
      deviceModel: data['deviceModel'],
      appVersion: data['appVersion'],
      raw: data['raw'],
      summary: data['summary'],
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sessionId': sessionId,
      'type': type,
      'startedAt': startedAt,
      'finishedAt': finishedAt,
      'timezoneOffsetMinutes': timezoneOffsetMinutes,
      'deviceModel': deviceModel,
      'appVersion': appVersion,
      'raw': raw,
      'summary': summary,
      'createdAt': createdAt,
    };
  }
}

class ReactionTimeRaw {
  final List<int> reactionTimesMs;
  final int falseStarts;
  final int misses;

  ReactionTimeRaw({
    required this.reactionTimesMs,
    required this.falseStarts,
    required this.misses,
  });

  Map<String, dynamic> toMap() {
    return {
      'reactionTimesMs': reactionTimesMs,
      'falseStarts': falseStarts,
      'misses': misses,
    };
  }
}

class ReactionTimeSummary {
  final double rtMedianMs;
  final double rtP90Ms;
  final double rtMeanMs;

  ReactionTimeSummary({
    required this.rtMedianMs,
    required this.rtP90Ms,
    required this.rtMeanMs,
  });

   Map<String, dynamic> toMap() {
    return {
      'rtMedianMs': rtMedianMs,
      'rtP90Ms': rtP90Ms,
      'rtMeanMs': rtMeanMs,
    };
  }
}

class GoNoGoRaw {
  final List<Map<String, dynamic>> trials;

  GoNoGoRaw({required this.trials});

   Map<String, dynamic> toMap() {
    return {
      'trials': trials,
    };
  }
}

class GoNoGoSummary {
  final int goNoGoCommissionErrors;
  final int goNoGoOmissionErrors;
  final double goNoGoAccuracy;
  final double goNoGoMedianGoRtMs;

  GoNoGoSummary({
    required this.goNoGoCommissionErrors,
    required this.goNoGoOmissionErrors,
    required this.goNoGoAccuracy,
    required this.goNoGoMedianGoRtMs,
  });

  Map<String, dynamic> toMap() {
    return {
      'goNoGoCommissionErrors': goNoGoCommissionErrors,
      'goNoGoOmissionErrors': goNoGoOmissionErrors,
      'goNoGoAccuracy': goNoGoAccuracy,
      'goNoGoMedianGoRtMs': goNoGoMedianGoRtMs,
    };
  }
}
