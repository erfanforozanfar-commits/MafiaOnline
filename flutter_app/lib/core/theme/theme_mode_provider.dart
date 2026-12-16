import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runtime theme preference. Settings screens can update this provider without
/// coupling their UI to MaterialApp or the router.
final themeModeProvider = StateProvider<ThemeMode>(
  (ref) => ThemeMode.dark,
);
