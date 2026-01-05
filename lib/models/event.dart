class Event {
  final int id;
  final String name;
  final String description;

  Event({required this.id, required this.name, required this.description});

  // Support both Strapi responses: with 'attributes' wrapper or flat fields.
  factory Event.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> source = json.containsKey('attributes') && json['attributes'] is Map
        ? Map<String, dynamic>.from(json['attributes'])
        : json;

    final int id = json['id'] ?? source['id'] ?? 0;
    final String name = (source['name'] ?? '').toString();
    final dynamic rawDescription = source['description'];
    final String description = _extractPlainText(rawDescription);

    return Event(id: id, name: name, description: description);
  }

  static String _extractPlainText(dynamic node) {
    if (node == null) return '';
    if (node is String) return node;
    if (node is List) return node.map((e) => _extractPlainText(e)).where((s) => s.isNotEmpty).join('\n');
    if (node is Map) {
      // Typical rich text format from Strapi: { type: 'paragraph', children: [...] }
      if (node.containsKey('text')) return node['text']?.toString() ?? '';
      if (node.containsKey('children')) return _extractPlainText(node['children']);
      // Fallback: try to concatenate common fields
      final buffer = StringBuffer();
      for (final v in node.values) {
        final s = _extractPlainText(v);
        if (s.isNotEmpty) {
          if (buffer.isNotEmpty) buffer.writeln();
          buffer.write(s);
        }
      }
      return buffer.toString();
    }
    return node.toString();
  }
}
