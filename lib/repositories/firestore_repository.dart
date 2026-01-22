
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/day_model.dart';
import '../models/session_model.dart';
import 'package:intl/intl.dart';

class FirestoreRepository {
  final FirebaseFirestore _firestore;
  final String _usersCollection = 'users';
  final String _daysSubcollection = 'days';
  final String _sessionsSubcollection = 'sessions';

  FirestoreRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> saveSession(String uid, SessionModel session) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .collection(_sessionsSubcollection)
          .doc(session.sessionId)
          .set(session.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<SessionModel?> fetchLastSessionByType(String uid, String type) async {
    try {
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .collection(_sessionsSubcollection)
          .where('type', isEqualTo: type)
          .orderBy('finishedAt', descending: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return SessionModel.fromFirestore(querySnapshot.docs.first);
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> upsertDayRecord(String uid, DayModel day) async {
    try {
      final dayId = DateFormat('yyyy-MM-dd').format(day.date);
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .collection(_daysSubcollection)
          .doc(dayId)
          .set(day.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DayModel>> fetchRecentDays(String uid, {int limit = 7}) async {
    try {
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .collection(_daysSubcollection)
          .orderBy('date', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs.map((doc) => DayModel.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
