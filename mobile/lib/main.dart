import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase not configured — push notifications unavailable
  }

  await Hive.initFlutter();
  await SecureStorage.initWeb();
  DioClient.instance.init();

  runApp(
    const ProviderScope(
      child: ItineraAIApp(),
    ),
  );
}
