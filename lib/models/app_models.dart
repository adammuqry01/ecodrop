class UserProfile {
  final String userId;
  final String fullName;
  final String email;
  final String district;
  double totalCo2Saved;
  final DateTime createdAt;

  UserProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.district,
    required this.totalCo2Saved,
    required this.createdAt,
  });
}

class RecyclingCenter {
  final String centerId;
  final String name;
  final String address;
  final String district;
  final String operatingHours;
  final List<String> acceptedMaterials;
  final String contactNumber;
  final String imageUrl;

  RecyclingCenter({
    required this.centerId,
    required this.name,
    required this.address,
    required this.district,
    required this.operatingHours,
    required this.acceptedMaterials,
    required this.contactNumber,
    required this.imageUrl,
  });
}

class RecyclingLog {
  final String logId;
  final String userId;
  final String centerId;
  final String centerName;
  final String materialType; // Plastic, Paper, Glass, Metal, E-Waste
  final double weightKg;
  final double co2SavedKg;
  final DateTime createdAt;

  RecyclingLog({
    required this.logId,
    required this.userId,
    required this.centerId,
    required this.centerName,
    required this.materialType,
    required this.weightKg,
    required this.co2SavedKg,
    required this.createdAt,
  });
}

class EcoBadge {
  final String badgeId;
  final String title;
  final String description;
  final String iconName;
  bool unlocked;
  final String requirementText;

  EcoBadge({
    required this.badgeId,
    required this.title,
    required this.description,
    required this.iconName,
    required this.unlocked,
    required this.requirementText,
  });
}
