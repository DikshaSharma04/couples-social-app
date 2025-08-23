class Event {
  final String id;
  final String hostId;
  final String title;
  final String description;
  final List<String> eventPhotos;
  final Map<String, dynamic> location;
  final String? privateAddress;
  final DateTime dateTime;
  final int? maxGuests;
  final String status;
  final String eventType;
  final String? theme;
  final DateTime createdAt;

  Event({
    required this.id,
    required this.hostId,
    required this.title,
    required this.description,
    required this.eventPhotos,
    required this.location,
    this.privateAddress,
    required this.dateTime,
    this.maxGuests,
    required this.status,
    required this.eventType,
    this.theme,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      hostId: json['host_id'],
      title: json['title'],
      description: json['description'] ?? '',
      eventPhotos: List<String>.from(json['event_photos'] ?? []),
      location: json['location'] ?? {},
      privateAddress: json['private_address'],
      dateTime: DateTime.parse(json['date_time']),
      maxGuests: json['max_guests'],
      status: json['status'] ?? 'active',
      eventType: json['event_type'] ?? '',
      theme: json['theme'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'host_id': hostId,
      'title': title,
      'description': description,
      'event_photos': eventPhotos,
      'location': location,
      'private_address': privateAddress,
      'date_time': dateTime.toIso8601String(),
      'max_guests': maxGuests,
      'status': status,
      'event_type': eventType,
      'theme': theme,
      'created_at': createdAt.toIso8601String(),
    };
  }
}