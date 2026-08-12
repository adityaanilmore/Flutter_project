class AppConstants {
  AppConstants._();

  static const String appName = 'TravelSync';
  static const String appVersion = '1.0.0';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String tripsCollection = 'trips';
  static const String messagesCollection = 'messages';
  static const String joinRequestsCollection = 'join_requests';

  // Trip categories
  static const List<String> tripCategories = [
    'Beach Escape',
    'Mountain Retreat',
    'Adventure Heaven',
    'City Break',
    'Cultural Journey',
    'Desert Landscape',
    'Food & Wine Trail',
    'Historical Landmark',
    'Island Getaway',
    'Lakeside Retreat',
    'Nature Reserve',
    'Romantic Getaway',
    'Snowy Escape',
    'Spiritual Journey',
    'Tropical Rainforest',
  ];

  // Join request statuses
  static const String statusPending = 'pending';
  static const String statusAccepted = 'accepted';
  static const String statusRejected = 'rejected';
}
