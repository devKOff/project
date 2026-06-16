import 'package:cloud_firestore/cloud_firestore.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getEvents() {
    return _firestore.collection('events').snapshots();
  }

  Future<void> addEvent({
    required String title,
    required DateTime date,
    required String creatorName,
    required String creatorColor,
  }) async {
    await _firestore.collection('events').add({
      'title': title,
      'date': Timestamp.fromDate(date),
      'creatorName': creatorName,
      'creatorColor': creatorColor,
      'createdAt': Timestamp.now(),
    });
  }
}