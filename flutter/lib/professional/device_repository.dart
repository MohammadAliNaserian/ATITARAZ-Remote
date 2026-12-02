class Device {
  Device({
    required this.id,
    required this.companyId,
    required String remoteId,
    required String name,
    this.favorite = false,
    this.credentialRef,
  })  : remoteId = remoteId.trim(),
        name = name.trim() {
    if ([id, companyId, this.remoteId, this.name]
        .any((value) => value.trim().isEmpty)) {
      throw ArgumentError('Device identifiers and name must not be empty.');
    }
  }

  final String id;
  final String companyId;
  final String remoteId;
  final String name;
  final bool favorite;
  // Opaque reference to protected storage, never a password.
  final String? credentialRef;

  Map<String, Object?> toRow() => {
        'id': id,
        'company_id': companyId,
        'remote_id': remoteId,
        'name': name,
        'favorite': favorite ? 1 : 0,
        'credential_ref': credentialRef,
      };

  factory Device.fromRow(Map<String, Object?> row) => Device(
        id: row['id'] as String,
        companyId: row['company_id'] as String,
        remoteId: row['remote_id'] as String,
        name: row['name'] as String,
        favorite: row['favorite'] == 1,
        credentialRef: row['credential_ref'] as String?,
      );
}

abstract class DeviceRepository {
  Future<List<Device>> listForCompany(String companyId);
  Future<void> insert(Device device);
  Future<void> rename(String id, String name);
  Future<void> setFavorite(String id, bool favorite);
  Future<void> delete(String id);
}
