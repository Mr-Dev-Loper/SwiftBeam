import 'dart:convert';

class FileMetadata {
  final String name;
  final int size;
  final String? checksum;
  final String? mimeType;

  FileMetadata({
    required this.name,
    required this.size,
    this.checksum,
    this.mimeType,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'size': size,
    'checksum': checksum,
    'mimeType': mimeType,
  };

  factory FileMetadata.fromJson(Map<String, dynamic> json) => FileMetadata(
    name: json['name'],
    size: json['size'],
    checksum: json['checksum'],
    mimeType: json['mimeType'],
  );

  String encode() => jsonEncode(toJson());
  
  factory FileMetadata.decode(String encoded) => 
      FileMetadata.fromJson(jsonDecode(encoded));
}
