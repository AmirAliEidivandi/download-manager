import 'package:drift/drift.dart';

import '../nearby/nearby_models.dart';
import 'database.dart';

class NearbyRepository {
  NearbyRepository(this._database);

  final AppDatabase _database;

  Future<NearbyIdentity?> loadIdentity() async {
    final row = await (_database.select(
      _database.nearbyIdentities,
    )..where((entry) => entry.id.equals(1))).getSingleOrNull();
    if (row == null) return null;
    return NearbyIdentity(
      deviceId: row.deviceId,
      deviceName: row.deviceName,
      pairingCode: row.pairingCode,
      discoverable: row.discoverable,
    );
  }

  Future<void> saveIdentity(NearbyIdentity identity) {
    return _database
        .into(_database.nearbyIdentities)
        .insertOnConflictUpdate(
          NearbyIdentitiesCompanion.insert(
            id: const Value(1),
            deviceId: identity.deviceId,
            deviceName: identity.deviceName,
            pairingCode: identity.pairingCode,
            discoverable: Value(identity.discoverable),
          ),
        );
  }

  Future<List<PairedDevice>> peers() async {
    final rows = await (_database.select(
      _database.pairedDevices,
    )..orderBy([(row) => OrderingTerm.asc(row.pairedAt)])).get();
    return [
      for (final row in rows)
        PairedDevice(
          id: row.id,
          name: row.name,
          host: row.host,
          port: row.port,
          pairingCode: row.pairingCode,
          pairedAt: row.pairedAt,
        ),
    ];
  }

  Future<void> upsertPeer(PairedDevice device) {
    return _database
        .into(_database.pairedDevices)
        .insertOnConflictUpdate(
          PairedDevicesCompanion.insert(
            id: device.id,
            name: device.name,
            host: device.host,
            port: device.port,
            pairingCode: device.pairingCode,
            pairedAt: device.pairedAt,
          ),
        );
  }

  Future<void> deletePeer(String id) {
    return (_database.delete(
      _database.pairedDevices,
    )..where((row) => row.id.equals(id))).go();
  }
}
