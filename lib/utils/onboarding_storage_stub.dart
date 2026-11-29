bool _memorySeen = false;

Future<bool> loadOnboardingSeen() async => _memorySeen;

Future<void> saveOnboardingSeen() async {
  _memorySeen = true;
}

