import 'dart:async';

/// Emits [combiner] of the latest value of every stream, once each stream has
/// emitted at least once. Used to drive a screen from several database queries.
Stream<T> combineLatest<T>(
  List<Stream<Object?>> streams,
  T Function(List<Object?> values) combiner,
) {
  late StreamController<T> controller;
  final subs = <StreamSubscription<Object?>>[];
  final values = List<Object?>.filled(streams.length, null);
  final seen = List<bool>.filled(streams.length, false);

  controller = StreamController<T>(
    onListen: () {
      for (var i = 0; i < streams.length; i++) {
        subs.add(
          streams[i].listen((v) {
            values[i] = v;
            seen[i] = true;
            if (seen.every((s) => s)) controller.add(combiner(List.of(values)));
          }, onError: controller.addError),
        );
      }
    },
    onCancel: () => Future.wait(subs.map((s) => s.cancel())),
  );
  return controller.stream;
}
