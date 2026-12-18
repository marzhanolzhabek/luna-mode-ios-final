import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrivateStorage {
  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _key = 'private_style_note';
  Future<String> readNote() async => await _storage.read(key: _key) ?? '';
  Future<void> saveNote(String text) => _storage.write(key: _key, value: text);
  Future<void> deleteNote() => _storage.delete(key: _key);
}
