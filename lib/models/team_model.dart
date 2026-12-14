class PurseModel {
  final double spent;
  final double remaining;
  final int availableSlots;
  final int availableOverseasSlots;

  PurseModel({
    required this.spent,
    required this.remaining,
    required this.availableSlots,
    required this.availableOverseasSlots,
  });

  factory PurseModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return PurseModel(spent: 0, remaining: 0, availableSlots: 0, availableOverseasSlots: 0);
    }
    return PurseModel(
      spent: (json['spent'] as num?)?.toDouble() ?? 0.0,
      remaining: (json['remaining'] as num?)?.toDouble() ?? 0.0,
      availableSlots: (json['availableSlots'] as num?)?.toInt() ?? 0,
      availableOverseasSlots: (json['availableOverseasSlots'] as num?)?.toInt() ?? 0,
    );
  }
}

class PlayerModel {
  final String name;
  final String status;   // 'Retained', 'Released', 'Retired'
  final String movement; // 'Retained', 'Released', 'Traded in', 'Retired'
  final bool isOverseas;

  PlayerModel({
    required this.name,
    required this.status,
    required this.movement,
    required this.isOverseas,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      name: json['name'] ?? '',
      status: json['status'] ?? 'Retained',
      movement: json['movement'] ?? 'Retained',
      isOverseas: json['isOverseas'] ?? false,
    );
  }
}

class TeamModel {
  final dynamic id;
  final String name;
  final String shortName;
  final String color;
  final String venue;
  final PurseModel purse;
  final List<PlayerModel> players;

  TeamModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.color,
    required this.venue,
    required this.purse,
    this.players = const [],
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      shortName: json['shortName'] ?? '',
      color: json['color'] ?? '#004BA0',
      venue: json['venue'] ?? 'India',
      purse: PurseModel.fromJson(json['purse']),
      players: (json['players'] as List<dynamic>?)
          ?.map((p) => PlayerModel.fromJson(p as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}