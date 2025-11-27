import 'package:flutter_riverpod/legacy.dart';

final passwordVisibilityProvider = StateProvider<bool>((ref) => true);
final loginCheckProvider = StateProvider<bool>((ref) => false);
