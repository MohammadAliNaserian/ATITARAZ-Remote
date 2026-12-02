enum RemotePresence { unknown, offline, online }

abstract class RemoteEngine {
  Future<RemotePresence> presence(String remoteId);
  Future<void> connect(String remoteId);
}

class DisconnectedRemoteEngine implements RemoteEngine {
  const DisconnectedRemoteEngine();

  @override
  Future<RemotePresence> presence(String remoteId) async =>
      RemotePresence.unknown;

  @override
  Future<void> connect(String remoteId) async {
    throw StateError('Remote engine has not been validated or integrated.');
  }
}
