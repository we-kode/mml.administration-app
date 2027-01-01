import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/player/record_player.dart';
import 'package:mml_admin/view_models/player/record_playback.dart';

void main() {
  test('describes the playback of its record only', () {
    var player = RecordPlayerService.withDependencies(
      createPlayer: () => throw UnimplementedError(),
      accessToken: (_) async => null,
      read: (_) async => null,
      showError: (_) {},
    );
    var vm = RecordPlaybackViewModel('a', player: player);
    expect((vm.isLoaded, vm.isPlaying, vm.progress), (false, false, 0));

    player.current.value = 'b';
    player.playing.value = true;
    expect((vm.isLoaded, vm.isPlaying), (false, false));

    player.current.value = 'a';
    player.duration.value = const Duration(seconds: 10);
    player.position.value = const Duration(seconds: 4);
    expect((vm.isLoaded, vm.isPlaying, vm.progress), (true, true, 0.4));

    player.position.value = const Duration(seconds: 11);
    expect(vm.progress, 1);
  });
}
