import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  // Get Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference for field records
  CollectionReference get _fieldRecordsCollection {
    final userId = _auth.currentUser?.uid ?? 'anonymous';
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('field_records');
  }

  /// Save a new field record to Firestore
  Future<String?> saveFieldRecord({
    required String cropType,
    required String diseaseName,
    required double confidence,
    required String severity,
    required String imageUrl,
    required String location,
    String? notes,
    String? plantName,          // ✅ ADD THIS
    String? scientificName,     // ✅ ADD THIS
    Map<String, dynamic>? diseaseInfo,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final docRef = await _fieldRecordsCollection.add({
        'userId': userId,
        'cropType': cropType,
        'diseaseName': diseaseName,
        'confidence': confidence,
        'severity': severity,
        'imageUrl': imageUrl,
        'location': location,
        'notes': notes ?? '',
        'plantName': plantName ?? 'Unknown',          // ✅ ADD THIS
        'scientificName': scientificName ?? 'Unknown', // ✅ ADD THIS
        'isTreated': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'diseaseInfo': diseaseInfo ?? {},
      });

      return docRef.id;
    } catch (e) {
      print('Error saving field record: $e');
      return null;
    }
  }

  /// Get all field records as a stream (real-time updates)
  Stream<QuerySnapshot> getFieldRecordsStream() {
    return _fieldRecordsCollection
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get all field records as a future (one-time fetch)
  Future<List<Map<String, dynamic>>> getFieldRecords() async {
    try {
      final querySnapshot = await _fieldRecordsCollection
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        
        // Convert Timestamp to formatted date
        if (data['createdAt'] != null) {
          final timestamp = data['createdAt'] as Timestamp;
          final date = timestamp.toDate();
          data['date'] = '${date.day} ${_getMonthName(date.month)} ${date.year}';
        } else {
          data['date'] = 'Unknown date';
        }
        
        return data;
      }).toList();
    } catch (e) {
      print('Error getting field records: $e');
      return [];
    }
  }

  /// Update field record
  Future<bool> updateFieldRecord(String docId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _fieldRecordsCollection.doc(docId).update(data);
      return true;
    } catch (e) {
      print('Error updating field record: $e');
      return false;
    }
  }

  /// Mark record as treated
  Future<bool> markAsTreated(String docId) async {
    return await updateFieldRecord(docId, {
      'isTreated': true,
      'treatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete field record
  Future<bool> deleteFieldRecord(String docId) async {
    try {
      await _fieldRecordsCollection.doc(docId).delete();
      return true;
    } catch (e) {
      print('Error deleting field record: $e');
      return false;
    }
  }

  /// Delete multiple records
  Future<bool> deleteMultipleRecords(List<String> docIds) async {
    try {
      final batch = _firestore.batch();
      for (final docId in docIds) {
        batch.delete(_fieldRecordsCollection.doc(docId));
      }
      await batch.commit();
      return true;
    } catch (e) {
      print('Error deleting multiple records: $e');
      return false;
    }
  }

  /// Add notes to a record
  Future<bool> addNotes(String docId, String notes) async {
    return await updateFieldRecord(docId, {'notes': notes});
  }

  /// Get month name helper
  String _getMonthName(int month) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month];
  }
}
