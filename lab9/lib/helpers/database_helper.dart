import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import '../models/contact.dart';

class ContactFields {
  static const String tableName = 'contacts';
  static const String id = 'id';
  static const String firestoreId = 'firestoreId';
  static const String name = 'name';
  static const String phoneNumber = 'phoneNumber';
  static const String isSynced = 'isSynced';
  static const String isDeleted = 'isDeleted'; // Add isDeleted
}

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper.internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper.internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final pathDB = await getDatabasesPath();
    final dbPath = path.join(pathDB, 'contacts_offline.db');

    return await openDatabase(
      dbPath,
      version: 3, // Bump version to 3 for Offline Queue
      onCreate: (Database db, int version) async {
        await db.execute(
          'CREATE TABLE ${ContactFields.tableName} ('
          '${ContactFields.id} INTEGER PRIMARY KEY AUTOINCREMENT, '
          '${ContactFields.firestoreId} TEXT, '
          '${ContactFields.name} TEXT, '
          '${ContactFields.phoneNumber} TEXT, '
          '${ContactFields.isSynced} INTEGER DEFAULT 0, '
          '${ContactFields.isDeleted} INTEGER DEFAULT 0)',
        );
        // Create Queue Table
        await db.execute(
          'CREATE TABLE ${QueueFields.tableName} ('
          '${QueueFields.id} INTEGER PRIMARY KEY AUTOINCREMENT, '
          '${QueueFields.action} TEXT, '
          '${QueueFields.contactId} INTEGER, '
          '${QueueFields.data} TEXT, '
          '${QueueFields.timestamp} TEXT)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Check if column already exists to prevent "duplicate column name" error
          var columns = await db.rawQuery(
            'PRAGMA table_info(${ContactFields.tableName})',
          );
          bool hasIsDeleted = columns.any(
            (column) => column['name'] == ContactFields.isDeleted,
          );

          if (!hasIsDeleted) {
            await db.execute(
              'ALTER TABLE ${ContactFields.tableName} ADD COLUMN ${ContactFields.isDeleted} INTEGER DEFAULT 0',
            );
          }
        }
        if (oldVersion < 3) {
          // Upgrade to v3: Add Queue Table
          await db.execute(
            'CREATE TABLE ${QueueFields.tableName} ('
            '${QueueFields.id} INTEGER PRIMARY KEY AUTOINCREMENT, '
            '${QueueFields.action} TEXT, '
            '${QueueFields.contactId} INTEGER, '
            '${QueueFields.data} TEXT, '
            '${QueueFields.timestamp} TEXT)',
          );
        }
      },
    );
  }

  // Insert และคืนค่า ID ของ Local
  Future<int> insertContact(Contact contact) async {
    final db = await database;
    return await db.insert(ContactFields.tableName, contact.toMap());
  }

  // Update ข้อมูล
  Future<int> updateContact(Contact contact) async {
    final db = await database;
    return await db.update(
      ContactFields.tableName,
      contact.toMap(),
      where: '${ContactFields.id} = ?',
      whereArgs: [contact.id],
    );
  }

  // Update เฉพาะสถานะ Sync และ firestoreId
  Future<void> updateSyncStatus(int localId, String firestoreId) async {
    final db = await database;
    await db.update(
      ContactFields.tableName,
      {ContactFields.isSynced: 1, ContactFields.firestoreId: firestoreId},
      where: '${ContactFields.id} = ?',
      whereArgs: [localId],
    );
  }

  // Delete ฟังก์ชันลบข้อมูลในเครื่อง (Hard Delete)
  Future<void> deleteContact(int id) async {
    final db = await database;
    await db.delete(
      ContactFields.tableName,
      where: '${ContactFields.id} = ?',
      whereArgs: [id],
    );
  }

  // Soft Delete: Mark as deleted and unsynced
  Future<void> softDeleteContact(int id) async {
    final db = await database;
    await db.update(
      ContactFields.tableName,
      {ContactFields.isDeleted: 1, ContactFields.isSynced: 0},
      where: '${ContactFields.id} = ?',
      whereArgs: [id],
    );
  }

  // ดึงข้อมูลทั้งหมด (ที่ไม่ถูก Deleted)
  Future<List<Contact>> getContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      ContactFields.tableName,
      where: '${ContactFields.isDeleted} = 0',
    );
    return List.generate(maps.length, (i) => Contact.fromMap(maps[i]));
  }

  // ดึงเฉพาะข้อมูลที่ยังไม่ได้ Sync (isSynced = 0 AND isDeleted = 0)
  Future<List<Contact>> getUnsyncedContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      ContactFields.tableName,
      where: '${ContactFields.isSynced} = ? AND ${ContactFields.isDeleted} = ?',
      whereArgs: [0, 0],
    );
    return List.generate(maps.length, (i) => Contact.fromMap(maps[i]));
  }

  // ดึงรายการที่รอการลบ (isDeleted = 1 AND isSynced = 0)
  Future<List<Contact>> getDeletedUnsyncedContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      ContactFields.tableName,
      where: '${ContactFields.isDeleted} = ? AND ${ContactFields.isSynced} = ?',
      whereArgs: [1, 0],
    );
    return List.generate(maps.length, (i) => Contact.fromMap(maps[i]));
  }

  // Check duplicate by name (Case Insensitive) - Excludes deleted contacts
  Future<bool> existsByName(String name) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      ContactFields.tableName,
      where: 'LOWER(${ContactFields.name}) = ? AND ${ContactFields.isDeleted} = 0',
      whereArgs: [name.toLowerCase().trim()],
    );
    return maps.isNotEmpty;
  }

  // Find by Firestore ID (To prevent duplicates during Sync)
  Future<Contact?> getContactByFirestoreId(String firestoreId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      ContactFields.tableName,
      where: '${ContactFields.firestoreId} = ?',
      whereArgs: [firestoreId],
    );
    if (maps.isNotEmpty) {
      return Contact.fromMap(maps.first);
    }
    return null;
  }

  // Delete Queue Item
  Future<void> deleteQueueItem(int id) async {
    final db = await database;
    await db.delete(
      QueueFields.tableName,
      where: '${QueueFields.id} = ?',
      whereArgs: [id],
    );
  }

  // Raw Lookup by ID (Ignores isDeleted/isSynced flags)
  Future<Contact?> getContactById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      ContactFields.tableName,
      where: '${ContactFields.id} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Contact.fromMap(maps.first);
    }
    return null;
  }

  // --- Offline Queue Support ---
  Future<void> enqueueAction(
    String action,
    int? contactId,
    String? data,
  ) async {
    final db = await database;
    await db.insert(QueueFields.tableName, {
      QueueFields.action: action,
      QueueFields.contactId: contactId,
      QueueFields.data: data,
      QueueFields.timestamp: DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getPendingActions() async {
    final db = await database;
    return await db.query(
      QueueFields.tableName,
      orderBy: '${QueueFields.timestamp} ASC', // Process in order FIFO
    );
  }
}

class QueueFields {
  static const String tableName = 'offline_queue';
  static const String id = 'id';
  static const String action = 'action'; // CREATE, UPDATE, DELETE
  static const String contactId = 'contact_id';
  static const String data = 'data'; // JSON snapshot
  static const String timestamp = 'timestamp';
}
