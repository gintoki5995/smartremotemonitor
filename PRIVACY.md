# Privacy

SmartRemoteMonitor is a modified version of RustDesk. This page describes what this version sends and to whom.

- **ID and relay server.** To make a device reachable, the app sends its ID, its public key and its network
  address to the server built into the app, or to the server you enter in Settings. When a direct connection is
  not possible, session traffic passes through that server's relay.
- **Session content.** Screen, input, audio, clipboard and files go to the device you connect with. They are
  encrypted end to end when the app shows the connection as secure. If the app warns that the connection is not
  secure, that protection is missing.
- **Update checks.** This version does not contact RustDesk's update service.
- **Accounts.** This version has no account login by default.
- **On your device.** Settings, recent connections, logs and recordings are kept on your device.

If you enter another server in Settings, that server's operator decides how it handles this data.
