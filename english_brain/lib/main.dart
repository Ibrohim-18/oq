import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/data/progress_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(EnglishBrainApp(store: SharedPreferencesProgressStore()));
}
