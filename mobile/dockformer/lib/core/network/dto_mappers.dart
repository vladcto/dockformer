import '../../features/auth/domain/auth_session.dart';
import '../../features/documents/domain/document.dart';
import '../../features/documents/domain/field.dart';
import '../utils/formatters.dart';

DocumentStatus parseStatus(String s) {
  // В UI показываем только два состояния: success и в работе.
  return s == 'success' ? DocumentStatus.success : DocumentStatus.processing;
}

DocField fieldFromJson(Map<String, dynamic> j) =>
    DocField(key: j['key'] as String, value: j['value'] as String);

Document documentFromJson(Map<String, dynamic> j) {
  final fields = (j['fields'] as List? ?? const [])
      .map((e) => fieldFromJson(e as Map<String, dynamic>))
      .toList();
  return Document(
    id: j['id'].toString(),
    name: (j['name'] ?? '') as String,
    status: parseStatus((j['status'] ?? 'neutral') as String),
    fields: fields,
    createdAt: j['createdAt'] != null
        ? parseServerDate(j['createdAt'] as String)
        : DateTime.now(),
    sizeBytes: (j['fileSize'] ?? j['size'] ?? 0) as int,
    hasFile: (j['hasFile'] as bool?) ?? false,
  );
}

AuthSession authSessionFromJson(Map<String, dynamic> j) {
  final user = j['user'] as Map<String, dynamic>?;
  return AuthSession(
    token: j['token'] as String,
    email: (user?['email'] ?? '') as String,
  );
}


