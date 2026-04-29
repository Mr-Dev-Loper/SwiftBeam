class Peer {
  final String id;
  final String name;
  final String ip;
  final int port;
  final bool isDesktop;

  Peer({
    required this.id,
    required this.name,
    required this.ip,
    required this.port,
    required this.isDesktop,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'ip': ip,
    'port': port,
    'isDesktop': isDesktop,
  };

  factory Peer.fromJson(Map<String, dynamic> json) => Peer(
    id: json['id'],
    name: json['name'],
    ip: json['ip'],
    port: json['port'],
    isDesktop: json['isDesktop'],
  );
}
