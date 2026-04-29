enum TransferType { sent, received }

class TransferHistory {
  final String id;
  final String fileName;
  final int fileSize;
  final String peerName;
  final DateTime timestamp;
  final bool isSuccess;
  final TransferType type;

  TransferHistory({
    required this.id,
    required this.fileName,
    required this.fileSize,
    required this.peerName,
    required this.timestamp,
    required this.isSuccess,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'fileSize': fileSize,
    'peerName': peerName,
    'timestamp': timestamp.toIso8601String(),
    'isSuccess': isSuccess,
    'type': type.index,
  };

  factory TransferHistory.fromJson(Map<String, dynamic> json) => TransferHistory(
    id: json['id'],
    fileName: json['fileName'],
    fileSize: json['fileSize'],
    peerName: json['peerName'],
    timestamp: DateTime.parse(json['timestamp']),
    isSuccess: json['isSuccess'],
    type: TransferType.values[json['type']],
  );
}
