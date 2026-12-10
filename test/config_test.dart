import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final embeddedCredentials = RegExp(r'mongodb(\+srv)?:\/\/[^:\s]+:[^@\s]+@');

  test('source and docs do not embed a MongoDB userinfo URI', () {
    for (final path in <String>[
      'lib/services/db_service.dart',
      'seed_mongo.js',
      'SECURITY.md',
      'README.md',
    ]) {
      final text = File(path).readAsStringSync();
      expect(embeddedCredentials.hasMatch(text), isFalse, reason: path);
    }
  });

  test('connection string is a compile-time define with an example file', () {
    final db = File('lib/services/db_service.dart').readAsStringSync();
    final seed = File('seed_mongo.js').readAsStringSync();
    final example = File('.env.example').readAsStringSync();
    final ignore = File('.gitignore').readAsStringSync();
    final readme = File('README.md').readAsStringSync();

    expect(db, contains("String.fromEnvironment('MONGODB_URI')"));
    expect(seed, contains('process.env.MONGODB_URI'));
    expect(seed, contains("require('dotenv').config()"));
    expect(example, contains('YOUR_USERNAME'));
    expect(example, contains('YOUR_PASSWORD'));
    expect(example, contains('YOUR_CLUSTER'));
    expect(ignore, contains('.env'));
    expect(ignore, contains('node_modules/'));
    expect(readme, contains('https://github.com/aniruddha-09/my-track'));
    expect(readme.contains('ani-coder01'), isFalse);
  });
}
