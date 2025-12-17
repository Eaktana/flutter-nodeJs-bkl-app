import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

final Logger logger = Logger(
  level: kReleaseMode ? Level.error : Level.debug,
  printer: PrettyPrinter(
    methodCount: kReleaseMode ? 0 : 2,
    errorMethodCount: 8,
    lineLength: 120,
    colors: !kReleaseMode,
    printEmojis: !kReleaseMode,
    dateTimeFormat:
        kReleaseMode ? DateTimeFormat.none : DateTimeFormat.onlyTimeAndSinceStart,
  ),
);
