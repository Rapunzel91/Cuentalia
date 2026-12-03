class Narrator {
  final String id;
  final String name;
  const Narrator({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory Narrator.fromJson(Map<String, dynamic> json) =>
      Narrator(id: json['id'] as String, name: json['name'] as String);
}
