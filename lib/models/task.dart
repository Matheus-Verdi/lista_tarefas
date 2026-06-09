class Task {
  int? id;
  String title;
  String? description;
  bool isDone;

  Task({this.id, required this.title, this.description, this.isDone = false});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'isDone': isDone ? 1 : 0,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      isDone: (map['isDone'] as int) == 1,
    );
  }
}
