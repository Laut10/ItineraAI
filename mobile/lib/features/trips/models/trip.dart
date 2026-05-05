class Trip {
  final String id;
  final String title;
  final String? description;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String? coverUrl;
  final List<TripMember> members;

  const Trip({
    required this.id,
    required this.title,
    this.description,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.coverUrl,
    required this.members,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        destination: json['destination'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        coverUrl: json['coverUrl'] as String?,
        members: (json['members'] as List<dynamic>? ?? [])
            .map((e) => TripMember.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  int get durationDays => endDate.difference(startDate).inDays + 1;
}

class TripMember {
  final String id;
  final String tripId;
  final String userId;
  final String role;
  final TripMemberUser user;

  const TripMember({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.role,
    required this.user,
  });

  factory TripMember.fromJson(Map<String, dynamic> json) => TripMember(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        userId: json['userId'] as String,
        role: json['role'] as String,
        user: TripMemberUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}

class TripMemberUser {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  const TripMemberUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  factory TripMemberUser.fromJson(Map<String, dynamic> json) => TripMemberUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        avatarUrl: json['avatarUrl'] as String?,
      );
}
