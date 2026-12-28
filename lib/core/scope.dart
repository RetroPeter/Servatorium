import 'package:flutter/widgets.dart';

import 'session.dart';

/// Gibt die Sitzung an alle Seiten weiter. Wer sie beim Aufbau liest, wird bei jeder Änderung neu aufgebaut.
class AppScope extends InheritedNotifier<Session> {
  const AppScope({super.key, required Session session, required super.child}) : super(notifier: session);
}

extension ScopeX on BuildContext {
  Session get session => dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
