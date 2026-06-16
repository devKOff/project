class EventModel {
  final String id;
  final String title;
  final DateTime date;
  final String creatorName;
  final String creatorColor;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.creatorName,
    required this.creatorColor,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date,
      'creatorName': creatorName,
      'creatorColor': creatorColor,
    };
  }

  factory EventModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return EventModel(
      id: id,
      title: map['title'] ?? '',
      date: (map['date']).toDate(),
      creatorName: map['creatorName'] ?? '',
      creatorColor: map['creatorColor'] ?? '',
    );
  }
}