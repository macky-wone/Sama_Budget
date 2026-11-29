import 'dart:io';
import 'package:path_provider/path_provider.dart';

const String _fileName = 'sama_budget_onboarding_seen_v1.flag';

Future<File> _getFlagFile() async {
  final dir = await getApplicationSupportDirectory();
  return File('${dir.path}/$_fileName');
}

Future<bool> loadOnboardingSeen() async {
  try {
    final file = await _getFlagFile();
    return await file.exists();
  } catch (_) {
    return false;
  }
}

Future<void> saveOnboardingSeen() async {
  try {
    final file = await _getFlagFile();
    await file.create(recursive: true);
    await file.writeAsString('1');
  } catch (_) {
    // Ignore les erreurs d'écriture sur les environnements restreints.
  }
}

