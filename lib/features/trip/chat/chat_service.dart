import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;
  String? get currentUserEmail => _auth.currentUser?.email;

  // Send a message
  Future<void> sendMessage(String tripId, String message) async {
    final String? currentUserId = _auth.currentUser?.uid;
    final String? currentUsername = _auth.currentUser?.displayName ?? _auth.currentUser?.email;
    
    if (currentUserId == null || message.trim().isEmpty) return;

    final Timestamp timestamp = Timestamp.now();

    Map<String, dynamic> messageData = {
      'senderId': currentUserId,
      'senderName': currentUsername,
      'message': message,
      'timestamp': timestamp,
    };

    await _firestore
        .collection('trips')
        .doc(tripId)
        .collection('messages')
        .add(messageData);
  }

  // Get messages stream
  Stream<QuerySnapshot> getMessages(String tripId) {
    return _firestore
        .collection('trips')
        .doc(tripId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Verify if a user is a member of the trip (assuming a 'members' array or similar logic exists in trips)
  Future<bool> isUserMemberOfTrip(String tripId) async {
    if (currentUserId == null) return false;
    
    try {
      DocumentSnapshot tripDoc = await _firestore.collection('trips').doc(tripId).get();
      if (tripDoc.exists && tripDoc.data() != null) {
        final data = tripDoc.data() as Map<String, dynamic>;
        
        // If the user is the creator
        if (data['creatorId'] == currentUserId) return true;

        // If the user is in the members list
        List<dynamic> members = data['members'] ?? [];
        if (members.contains(currentUserId)) return true;
        
        return false;
      }
    } catch (e) {
      // Handle error
    }
    return false;
  }
}
