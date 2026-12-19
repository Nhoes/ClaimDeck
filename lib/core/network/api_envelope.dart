/// The claiminme API uses a consistent envelope:
/// success: { title, status, data: ... }
/// list:    { title, status, data: [...] } or paginated { title, status, data: { data: [...], links, meta } }
/// error:   { title, status, error: { message } }
class ApiEnvelope {
  ApiEnvelope._();

  /// Pull `data` out of a success envelope. The Laravel resources collapse
  /// `data` to the bare list/object, so callers must accept either shape.
  static Object? data(Object? body) {
    if (body is Map<String, dynamic>) {
      return body.containsKey('data') ? body['data'] : body;
    }
    return body;
  }

  /// Extract a list payload that may be wrapped in `{ data: [...] }` (paginated)
  /// or already be a bare list (collection resources).
  static List<dynamic> list(Object? body) {
    final root = data(body);
    if (root is List) return root;
    if (root is Map<String, dynamic>) {
      final inner = root['data'];
      if (inner is List) return inner;
    }
    return const [];
  }

  /// Extract pagination meta when present, or null for non-paginated responses.
  ///
  /// Laravel paginated resources place `meta` at the top level alongside
  /// `data` (`{ data: [...], meta: {...} }`). Some collections instead nest it
  /// under `data` (`{ data: { data: [...], meta: {...} } }`), so check both.
  static PaginationMeta? meta(Object? body) {
    if (body is Map<String, dynamic>) {
      final topMeta = body['meta'];
      if (topMeta is Map<String, dynamic>) {
        return PaginationMeta.fromJson(topMeta);
      }
    }
    final root = data(body);
    if (root is Map<String, dynamic>) {
      final meta = root['meta'];
      if (meta is Map<String, dynamic>) return PaginationMeta.fromJson(meta);
    }
    return null;
  }
}

class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}
