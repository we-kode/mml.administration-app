/// Keys, under which the app stores its data on the device. The stored
/// [key]s never change, so the data of older versions is found.
enum StorageKey {
  /// Key of the app at the server.
  appKey('appKey'),

  /// Identifier of the app at the server.
  clientId('clientId'),

  /// Name of the server.
  serverName('serverName'),

  /// Access token of the admin.
  accessToken('a'),

  /// Expiry of the access token.
  accessTokenExpires('ae'),

  /// Refresh token of the admin.
  refreshToken('r'),

  /// Source folder of the last tagging session, which belongs to the device.
  taggingFolder('taggingFolder'),

  /// Whether the records are shown in folders.
  folderView('isFolderView', personal: true),

  /// Grouping of the records list. Older versions did not store it on the
  /// server, so it is [newOnServer].
  recordGrouping('recordGrouping', personal: true, newOnServer: true),

  /// Whether the headers of the date and album groups show the album above
  /// the date. Older versions did not store it, so it is [newOnServer].
  groupAlbumFirst('groupAlbumFirst', personal: true, newOnServer: true),

  /// Time after which cached images are removed.
  cacheDuration('cacheDuration', personal: true),

  /// Default validity in hours of share links.
  shareValidForHours('shareValidForHours', personal: true),

  /// Default single use flag of share links.
  shareSingleUse('shareSingleUse', personal: true),

  /// Default allow listening flag of share links.
  shareAllowListening('shareAllowListening', personal: true),

  /// Whether share links are created with the defaults without asking.
  shareUseDefaults('shareUseDefaults', personal: true),

  /// Theme mode chosen by the admin.
  themeMode('themeMode', personal: true),

  /// Color palette chosen by the admin.
  colorPalette('colorPalette', personal: true),

  /// Language chosen by the admin.
  language('language', personal: true);

  /// Name, under which the value is stored.
  final String key;

  /// Whether the value is a personal setting of the admin, which is stored on
  /// the server, too, and follows the admin to other devices.
  final bool personal;

  /// Whether the personal setting may be missing on the server, because
  /// older versions did not send it. Then the value of this device is kept
  /// and sent instead of being reset.
  final bool newOnServer;

  const StorageKey(this.key, {this.personal = false, this.newOnServer = false});
}
