class MatchModel {
  final dynamic id; // Make sure this is dynamic or String
  final String name;
  final String status;

  MatchModel({required this.id, required this.name, required this.status});

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'],
      name: json['name'],
      status: json['status'],
    );
  }
}