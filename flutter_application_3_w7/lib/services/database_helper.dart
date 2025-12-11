import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

import '../models/contact.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _storageKey = 'flutter_contacts_app';
  static const _dbName = 'contacts.db';
  static const _table = 'contacts';

  Database? _db;
  SharedPreferences? _prefs;

  Future<void> _initStorage() async {
    if (kIsWeb) {
      // Web: SharedPreferences JSON storage
      _prefs ??= await SharedPreferences.getInstance();
      return;
    }

    if (_db != null) return;

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            imagePath TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<Contact>> getContacts() async {
    await _initStorage();

    final items = <Contact>[];
    if (_prefs != null) {
      // SharedPreferences (web)
      final jsonStr = _prefs?.getString('$_storageKey:contacts');
      if (jsonStr != null) {
        try {
          final list = jsonDecode(jsonStr) as List;
          items.addAll(list.map((item) => Contact.fromMap(Map<String, dynamic>.from(item))));
        } catch (e) {
          // ignore: avoid_print
          print('Prefs decode error: $e');
        }
      }
    } else if (_db != null) {
      final rows = await _db!.query(_table, orderBy: 'id DESC');
      items.addAll(rows.map((row) => Contact.fromMap(row)));
    }

    return items;
  }

  // READ: Get single contact by ID
  Future<Contact?> getContact(int id) async {
    await _initStorage();

    if (_prefs != null) {
      // SharedPreferences (web)
      final contacts = await getContacts();
      try {
        return contacts.firstWhere((contact) => contact.id == id);
      } catch (e) {
        return null;
      }
    } else if (_db != null) {
      final rows = await _db!.query(
        _table,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isNotEmpty) {
        return Contact.fromMap(rows.first);
      }
    }

    return null;
  }

  // CREATE: Insert new contact
  Future<void> insertContact(Contact contact) async {
    await _initStorage();

    if (_prefs != null) {
      // Use SharedPreferences
      final contacts = await getContacts();
      
      // Generate ID for web
      int maxId = contacts.isEmpty ? 0 : (contacts.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b));
      contact.id = maxId + 1;
      
      contacts.add(contact);
      await _prefs!.setString(
        '$_storageKey:contacts',
        jsonEncode(contacts.map((c) => c.toMap()).toList()),
      );
    } else if (_db != null) {
      final id = await _db!.insert(_table, contact.toMap(withoutId: true));
      contact.id = id;
    }
  }

  // UPDATE: Update existing contact
  Future<void> updateContact(Contact contact) async {
    await _initStorage();

    if (contact.id == null) {
      throw Exception('Contact ID cannot be null for update operation');
    }

    if (_prefs != null) {
      // Use SharedPreferences
      final contacts = await getContacts();
      final index = contacts.indexWhere((c) => c.id == contact.id);
      
      if (index != -1) {
        contacts[index] = contact;
        await _prefs!.setString(
          '$_storageKey:contacts',
          jsonEncode(contacts.map((c) => c.toMap()).toList()),
        );
      } else {
        throw Exception('Contact not found');
      }
    } else if (_db != null) {
      await _db!.update(
        _table,
        contact.toMap(withoutId: true),
        where: 'id = ?',
        whereArgs: [contact.id],
      );
    }
  }

  // DELETE: Delete contact by ID
  Future<void> deleteContact(int id) async {
    await _initStorage();

    if (_prefs != null) {
      // Use SharedPreferences
      final contacts = await getContacts();
      final initialLength = contacts.length;
      contacts.removeWhere((c) => c.id == id);
      
      if (contacts.length == initialLength) {
        throw Exception('Contact with ID $id not found');
      }
      
      await _prefs!.setString(
        '$_storageKey:contacts',
        jsonEncode(contacts.map((c) => c.toMap()).toList()),
      );
    } else if (_db != null) {
      final count = await _db!.delete(
        _table,
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (count == 0) {
        throw Exception('Contact with ID $id not found');
      }
    }
  }

  // DELETE: Delete all contacts
  Future<void> deleteAllContacts() async {
    await _initStorage();

    if (_prefs != null) {
      await _prefs!.remove('$_storageKey:contacts');
    } else if (_db != null) {
      await _db!.delete(_table);
    }
  }
}
