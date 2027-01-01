import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_models.dart';

class AppProvider with ChangeNotifier {
  // Authentication State
  UserProfile? _currentUser;
  bool _isLoggedIn = false;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // Eco-Reminders State
  bool _ecoRemindersEnabled = true;
  bool get ecoRemindersEnabled => _ecoRemindersEnabled;
  void toggleEcoReminders(bool val) {
    _ecoRemindersEnabled = val;
    notifyListeners();
  }

  // Mock Centers Data (Kuala Nerus & Kuala Terengganu)
  final List<RecyclingCenter> _centers = [
    RecyclingCenter(
      centerId: 'c1',
      name: 'UMT Eco-Hub & Recycling Center',
      address: 'Universiti Malaysia Terengganu, 21030 Kuala Nerus, Terengganu',
      district: 'Kuala Nerus',
      operatingHours: 'Mon - Fri: 8:00 AM - 5:00 PM',
      acceptedMaterials: ['Plastic', 'Paper', 'E-Waste', 'Glass'],
      contactNumber: '+609-6684100',
      imageUrl: 'https://images.unsplash.com/photo-1532996122724-e3c3fa4a0d5d?w=600&auto=format&fit=crop&q=80',
    ),
    RecyclingCenter(
      centerId: 'c2',
      name: 'Gong Badak Community Recycling Station',
      address: 'Jalan Gong Badak, 21300 Kuala Nerus, Terengganu',
      district: 'Kuala Nerus',
      operatingHours: 'Daily: 9:00 AM - 6:00 PM',
      acceptedMaterials: ['Plastic', 'Paper', 'Metal', 'Glass'],
      contactNumber: '+609-6661234',
      imageUrl: 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?w=600&auto=format&fit=crop&q=80',
    ),
    RecyclingCenter(
      centerId: 'c3',
      name: 'Batu Buruk Green Drop-off Point',
      address: 'Pantai Batu Buruk, 20400 Kuala Terengganu, Terengganu',
      district: 'Kuala Terengganu',
      operatingHours: 'Mon - Sat: 8:30 AM - 4:30 PM',
      acceptedMaterials: ['Plastic', 'Metal', 'Paper', 'E-Waste'],
      contactNumber: '+609-6223344',
      imageUrl: 'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=600&auto=format&fit=crop&q=80',
    ),
    RecyclingCenter(
      centerId: 'c4',
      name: 'KT Municipal Solid Waste Recovery Hub',
      address: 'Kawasan Perindustrian Gong Badak, 21300 Kuala Nerus',
      district: 'Kuala Nerus',
      operatingHours: 'Mon - Fri: 8:00 AM - 4:00 PM',
      acceptedMaterials: ['Plastic', 'Metal', 'Glass', 'Paper', 'E-Waste'],
      contactNumber: '+609-6271999',
      imageUrl: 'https://images.unsplash.com/photo-1611284353716-1777528ae32f?w=600&auto=format&fit=crop&q=80',
    ),
    RecyclingCenter(
      centerId: 'c5',
      name: 'UniSZA Sustainability Center',
      address: 'Universiti Sultan Zainal Abidin, 21300 Kuala Nerus',
      district: 'Kuala Nerus',
      operatingHours: 'Mon - Fri: 8:30 AM - 5:00 PM',
      acceptedMaterials: ['Paper', 'Plastic', 'E-Waste'],
      contactNumber: '+609-6688800',
      imageUrl: 'https://images.unsplash.com/photo-1532996122724-e3c3fa4a0d5d?w=600&auto=format&fit=crop&q=80',
    ),
  ];

  List<RecyclingCenter> get centers => _centers;

  // Recycling Logs
  final List<RecyclingLog> _logs = [];

  List<RecyclingLog> get logs => _logs.where((l) => _currentUser == null || l.userId == _currentUser!.userId).toList();

  // Eco Badges
  final List<EcoBadge> _badges = [
    EcoBadge(
      badgeId: 'b1',
      title: 'Green Novice',
      description: 'Logged your first recycling drop-off.',
      iconName: 'eco',
      unlocked: true,
      requirementText: 'Complete 1 drop-off',
    ),
    EcoBadge(
      badgeId: 'b2',
      title: 'Carbon Cutter',
      description: 'Saved over 25 kg of CO2 equivalent emissions.',
      iconName: 'bolt',
      unlocked: true,
      requirementText: 'Save 25 kg CO2e',
    ),
    EcoBadge(
      badgeId: 'b3',
      title: 'Plastic Guardian',
      description: 'Recycled more than 10 kg of plastic waste.',
      iconName: 'recycling',
      unlocked: false,
      requirementText: 'Recycle 10 kg Plastic',
    ),
    EcoBadge(
      badgeId: 'b4',
      title: 'Campus Sustainability Champion',
      description: 'Reached 100 kg total recycled materials.',
      iconName: 'military_tech',
      unlocked: false,
      requirementText: 'Recycle 100 kg Total',
    ),
  ];

  List<EcoBadge> get badges => _badges;

  // Emission Factors
  double getEmissionFactor(String materialType) {
    switch (materialType.toLowerCase()) {
      case 'metal':
      case 'aluminum':
        return 9.0;
      case 'e-waste':
        return 4.2;
      case 'plastic':
        return 1.5;
      case 'paper':
        return 1.3;
      case 'glass':
        return 0.5;
      default:
        return 1.0;
    }
  }

  // Registered Users Storage Fallback
  final Map<String, UserProfile> _registeredUsers = {
    'adam.muqri@student.umt.edu.my': UserProfile(
      userId: 'u1',
      fullName: 'Adam Muqri bin Hasni Kusaidi',
      email: 'adam.muqri@student.umt.edu.my',
      district: 'Kuala Nerus',
      totalCo2Saved: 0.0,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
  };

  final Map<String, String> _userPasswords = {
    'adam.muqri@student.umt.edu.my': 'password123',
  };

  // Cloud Firestore Sync for Logs
  Future<void> _fetchUserLogsFromFirestore(String userId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('recycling_logs')
          .where('userId', isEqualTo: userId)
          .get();

      _logs.removeWhere((l) => l.userId == userId);

      if (querySnapshot.docs.isNotEmpty) {
        for (var doc in querySnapshot.docs) {
          final data = doc.data();
          _logs.add(RecyclingLog(
            logId: doc.id,
            userId: data['userId'] ?? userId,
            centerId: data['centerId'] ?? '',
            centerName: data['centerName'] ?? '',
            materialType: data['materialType'] ?? 'Plastic',
            weightKg: (data['weightKg'] ?? 0.0).toDouble(),
            co2SavedKg: (data['co2SavedKg'] ?? 0.0).toDouble(),
            createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : DateTime.now(),
          ));
        }
      }
      _logs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      updateUserCo2();
      checkBadges();
      notifyListeners();
    } catch (e) {
      print('Fetch logs error: $e');
    }
  }

  // Authentication Methods with Real Firebase Auth & Firestore Sync
  Future<String?> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    try {
      UserCredential cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );
      String uid = cred.user!.uid;

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        _currentUser = UserProfile(
          userId: uid,
          fullName: data['fullName'] ?? 'Eco User',
          email: data['email'] ?? cleanEmail,
          district: data['district'] ?? 'Kuala Nerus',
          totalCo2Saved: (data['totalCo2Saved'] ?? 0.0).toDouble(),
          createdAt: DateTime.now(),
        );
      } else {
        _currentUser = UserProfile(
          userId: uid,
          fullName: cleanEmail.split('@').first,
          email: cleanEmail,
          district: 'Kuala Nerus',
          totalCo2Saved: 0.0,
          createdAt: DateTime.now(),
        );
      }
      _isLoggedIn = true;
      await _fetchUserLogsFromFirestore(uid);
      notifyListeners();
      return null; // Success!
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Login Error: ${e.code} - ${e.message}');
      if (_registeredUsers.containsKey(cleanEmail) && _userPasswords[cleanEmail] == cleanPassword) {
        _currentUser = _registeredUsers[cleanEmail];
        _isLoggedIn = true;
        await _fetchUserLogsFromFirestore(_currentUser!.userId);
        notifyListeners();
        return null;
      }
      return e.message ?? e.code;
    } catch (e) {
      if (_registeredUsers.containsKey(cleanEmail) && _userPasswords[cleanEmail] == cleanPassword) {
        _currentUser = _registeredUsers[cleanEmail];
        _isLoggedIn = true;
        await _fetchUserLogsFromFirestore(_currentUser!.userId);
        notifyListeners();
        return null;
      }
      return e.toString();
    }
  }

  Future<String?> register(String fullName, String email, String district, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    String uid = 'u_${DateTime.now().millisecondsSinceEpoch}';

    try {
      UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );
      uid = cred.user?.uid ?? uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'userId': uid,
        'fullName': fullName.trim(),
        'email': cleanEmail,
        'district': district,
        'totalCo2Saved': 0.0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('FIREBASE REGISTER SUCCESS: uid=$uid, email=$cleanEmail');
    } on FirebaseAuthException catch (e) {
      print('FIREBASE AUTH REGISTER ERROR: ${e.code} - ${e.message}');
      return e.message ?? e.code;
    } catch (e) {
      print('FIREBASE REGISTER ERROR: $e');
      return e.toString();
    }

    final newUser = UserProfile(
      userId: uid,
      fullName: fullName.trim(),
      email: cleanEmail,
      district: district,
      totalCo2Saved: 0.0,
      createdAt: DateTime.now(),
    );

    _registeredUsers[cleanEmail] = newUser;
    _userPasswords[cleanEmail] = cleanPassword;
    _currentUser = newUser;
    _isLoggedIn = true;
    await _fetchUserLogsFromFirestore(uid);
    notifyListeners();
    return null; // Success!
  }

  void logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  // CRUD Operations with Real Firestore sync
  void addLog({
    required String centerId,
    required String centerName,
    required String materialType,
    required double weightKg,
  }) async {
    final factor = getEmissionFactor(materialType);
    final co2 = weightKg * factor;
    final userId = _currentUser?.userId ?? 'u1';

    final newLog = RecyclingLog(
      logId: 'l_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      centerId: centerId,
      centerName: centerName,
      materialType: materialType,
      weightKg: weightKg,
      co2SavedKg: co2,
      createdAt: DateTime.now(),
    );

    _logs.insert(0, newLog);
    updateUserCo2();
    checkBadges();
    notifyListeners();

    try {
      DocumentReference docRef = await FirebaseFirestore.instance.collection('recycling_logs').add({
        'userId': userId,
        'centerId': centerId,
        'centerName': centerName,
        'materialType': materialType,
        'weightKg': weightKg,
        'co2SavedKg': co2,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('FIREBASE ADD LOG SUCCESS: docId=${docRef.id}');

      if (userId.length > 5) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'totalCo2Saved': calculateTotalCo2(),
        }).catchError((_) {});
      }
    } catch (e) {
      print('Add log firestore error: $e');
    }
  }

  void updateLog({
    required String logId,
    required String centerId,
    required String centerName,
    required String materialType,
    required double weightKg,
  }) async {
    final index = _logs.indexWhere((l) => l.logId == logId);
    if (index != -1) {
      final factor = getEmissionFactor(materialType);
      final co2 = weightKg * factor;

      _logs[index] = RecyclingLog(
        logId: logId,
        userId: _logs[index].userId,
        centerId: centerId,
        centerName: centerName,
        materialType: materialType,
        weightKg: weightKg,
        co2SavedKg: co2,
        createdAt: _logs[index].createdAt,
      );
      updateUserCo2();
      checkBadges();
      notifyListeners();

      try {
        if (!logId.startsWith('l_')) {
          await FirebaseFirestore.instance.collection('recycling_logs').doc(logId).update({
            'centerId': centerId,
            'centerName': centerName,
            'materialType': materialType,
            'weightKg': weightKg,
            'co2SavedKg': co2,
          });
        }
        final userId = _currentUser?.userId;
        if (userId != null && userId.length > 5) {
          await FirebaseFirestore.instance.collection('users').doc(userId).update({
            'totalCo2Saved': calculateTotalCo2(),
          }).catchError((_) {});
        }
      } catch (e) {
        print('Update log firestore error: $e');
      }
    }
  }

  void deleteLog(String logId) async {
    _logs.removeWhere((l) => l.logId == logId);
    updateUserCo2();
    notifyListeners();

    try {
      if (!logId.startsWith('l_')) {
        await FirebaseFirestore.instance.collection('recycling_logs').doc(logId).delete();
      } else {
        final query = await FirebaseFirestore.instance
            .collection('recycling_logs')
            .where('userId', isEqualTo: _currentUser?.userId)
            .get();
        for (var doc in query.docs) {
          if (doc.id == logId) {
            await doc.reference.delete();
          }
        }
      }

      final userId = _currentUser?.userId;
      if (userId != null && userId.length > 5) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'totalCo2Saved': calculateTotalCo2(),
        }).catchError((_) {});
      }
      print('FIREBASE DELETE LOG SUCCESS: logId=$logId');
    } catch (e) {
      print('Delete log firestore error: $e');
    }
  }

  double calculateTotalCo2() {
    return logs.fold(0.0, (sum, item) => sum + item.co2SavedKg);
  }

  void updateUserCo2() {
    if (_currentUser != null) {
      _currentUser!.totalCo2Saved = calculateTotalCo2();
    }
  }

  void checkBadges() {
    final totalCo2 = calculateTotalCo2();
    final totalWeight = logs.fold(0.0, (sum, item) => sum + item.weightKg);

    for (var badge in _badges) {
      if (badge.badgeId == 'b1' && logs.isNotEmpty) {
        badge.unlocked = true;
      }
      if (badge.badgeId == 'b2' && totalCo2 >= 25.0) {
        badge.unlocked = true;
      }
      if (badge.badgeId == 'b3' && totalWeight >= 10.0) {
        badge.unlocked = true;
      }
      if (badge.badgeId == 'b4' && totalWeight >= 100.0) {
        badge.unlocked = true;
      }
    }
  }
}
