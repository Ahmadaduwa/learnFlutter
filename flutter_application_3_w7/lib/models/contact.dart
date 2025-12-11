class Contact {
  int? id;
  String name = "";
  String phoneNumber = "";
  String imagePath = "";

  Contact(this.name, this.phoneNumber, this.imagePath, {this.id});

  Map<String, dynamic> toMap({bool withoutId = false}) {
    final map = <String, dynamic>{
      'name': name,
      'phone': phoneNumber,
      'imagePath': imagePath,
    };
    if (!withoutId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      map['name'] as String,
      map['phone'] as String,
      map['imagePath'] as String,
      id: map['id'] as int?,
    );
  }
}