import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/local/local_storage.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final options = DefaultFirebaseOptions.currentPlatform;
  await Firebase.initializeApp(options: options);
  if (options.projectId == 'demo-mood-habits') {
    const host = String.fromEnvironment('AUTH_HOST');
    await FirebaseAuth.instance.useAuthEmulator(
      host.isEmpty ? '127.0.0.1' : host,
      9099,
      automaticHostMapping: host.isEmpty,
    );
  }
  await LocalStorage.init();

  runApp(MoodHabitsApp(storage: LocalStorage()));
}
