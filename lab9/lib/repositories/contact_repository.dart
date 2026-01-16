import 'package:connectivity_plus/connectivity_plus.dart';
import '../helpers/database_helper.dart';
import '../helpers/firestore_helper.dart';
import '../models/contact.dart';

class SyncResult {
  final int totalProcessed;
  final int successCount;
  final int errorCount;
  final String? errorMessage;

  SyncResult({
    required this.totalProcessed,
    required this.successCount,
    required this.errorCount,
    this.errorMessage,
  });

  bool get hasError => errorCount > 0 || errorMessage != null;
}

class ContactRepository {
  final _dbHelper = DatabaseHelper();
  final _firestoreHelper = FirestoreHelper();

  // เช็คสถานะอินเทอร์เน็ต
  Future<bool> _isConnected() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  // 1. เพิ่มข้อมูล (Offline Queue Log)
  Future<void> addContact(Contact contact, {bool skipSync = false}) async {
    contact.isSynced = 0;
    int localId = await _dbHelper.insertContact(contact);
    contact.id = localId;

    // Log to Queue (Snapshot at creation)
    await _dbHelper.enqueueAction(
      'CREATE',
      localId,
      contact.toJson(), // Use new toJson() helper
    );

    // Trigger Sync (await to ensure completion)
    if (!skipSync) {
      await syncData();
    }
  }

  // Support Bulk Import from API
  Future<Map<String, int>> batchAddContacts(List<Contact> contacts) async {
    int importedCount = 0;
    int skippedCount = 0;
    
    // Add all contacts without syncing each one
    for (var contact in contacts) {
      bool exists = await _dbHelper.existsByName(contact.name);
      if (!exists) {
        // skipSync=true ให้ skip sync แต่ละตัว
        await addContact(contact, skipSync: true);
        importedCount++;
      } else {
        skippedCount++;
      }
    }
    
    // Sync all at once after adding all contacts
    if (importedCount > 0) {
      await syncData();
    }
    
    return {'imported': importedCount, 'skipped': skippedCount};
  }

  // 2. แก้ไขข้อมูล (Offline Queue Log)
  Future<void> updateContact(Contact contact) async {
    contact.isSynced = 0;
    await _dbHelper.updateContact(contact);

    // Log to Queue
    await _dbHelper.enqueueAction('UPDATE', contact.id, contact.toJson());

    // Trigger Sync (await to ensure completion)
    await syncData();
  }

  // 3. ลบข้อมูล (Offline Queue Log)
  Future<void> deleteContact(Contact contact) async {
    if (contact.id != null) {
      await _dbHelper.softDeleteContact(contact.id!);

      // Log to Queue (We only need ID for delete, but snapshot helps debugging)
      await _dbHelper.enqueueAction('DELETE', contact.id, contact.toJson());
    }
    // Trigger Sync (await to ensure completion)
    await syncData();
  }

  // Robust Sync: Process Queue -> Then Pull
  Future<SyncResult> syncData() async {
    if (!(await _isConnected())) {
      return SyncResult(
        totalProcessed: 0,
        successCount: 0,
        errorCount: 0,
        errorMessage: 'No Internet',
      );
    }

    int success = 0;
    int errors = 0;

    // STEP 1: Process Offline Queue (FIFO)
    try {
      List<Map<String, dynamic>> queue = await _dbHelper.getPendingActions();
      for (var task in queue) {
        try {
          int taskId = task['id'];
          String action = task['action'];
          int contactId = task['contact_id'];
          String dataJson = task['data'] ?? "{}";
          Contact contact = Contact.fromJson(dataJson);

          if (action == 'CREATE') {
            // Push to Firestore
            String firestoreId = await _firestoreHelper.addContactReturnId(
              contact,
            );
            // Update Local: Set Sync=1, Set FirestoreID
            await _dbHelper.updateSyncStatus(contactId, firestoreId);
          } else if (action == 'UPDATE') {
            // Fetch latest local state to get current firestoreId if available
            var currentLocal = await _dbHelper.getContactById(contactId);

            if (currentLocal != null && currentLocal.firestoreId != null) {
              contact.firestoreId =
                  currentLocal.firestoreId; // Ensure we have ID
              // contact.id = currentLocal.id; // Keep local ID consistent
              await _firestoreHelper.updateContact(contact);
              await _dbHelper.updateSyncStatus(contactId, contact.firestoreId!);
            } else {
              print(
                "Skipping UPDATE for $contactId: No FirestoreID found on device.",
              );
            }
          } else if (action == 'DELETE') {
            // Try to find local record (soft deleted or not) to get FirestoreID
            var currentLocal = await _dbHelper.getContactById(contactId);

            String? fid = currentLocal?.firestoreId ?? contact.firestoreId;
            if (fid != null) {
              try {
                await _firestoreHelper.deleteContact(fid);
              } catch (e) {
                print("Firestore delete warning: $e"); // Ignore 404
              }
              // Hard Delete Local
              await _dbHelper.deleteContact(contactId);
            } else {
              // Must be local-only delete
              await _dbHelper.deleteContact(contactId);
            }
          }

          // Task Success: Remove from Queue
          await _dbHelper.deleteQueueItem(taskId);
          success++;
        } catch (e) {
          print("Queue Error item ${task['id']}: $e");
          errors++;
          // Decide: If a critical failure happens, we might want to stop to preserve order.
          // For now, we continue to try subsequent items.
        }
      }
    } catch (e) {
      print("Queue processing failed: $e");
    }

    // STEP 2: Pull updates from Cloud (Down-Sync)
    try {
      List<Contact> cloudContacts = await _firestoreHelper.getAllContacts();
      for (var cloudContact in cloudContacts) {
        if (cloudContact.firestoreId == null) continue;
        Contact? localContact = await _dbHelper.getContactByFirestoreId(
          cloudContact.firestoreId!,
        );

        if (localContact != null) {
          if (localContact.isSynced == 1) {
            // Only update if clean (respect dirty check)
            cloudContact.id = localContact.id;
            cloudContact.isSynced = 1;
            await _dbHelper.updateContact(cloudContact);
          }
        } else {
          // New
          bool existsName = await _dbHelper.existsByName(cloudContact.name);
          if (!existsName) {
            cloudContact.isSynced = 1;
            await _dbHelper.insertContact(cloudContact);
          }
        }
      }
    } catch (e) {
      print("Pull Sync Failed: $e");
      return SyncResult(
        totalProcessed: success + errors,
        successCount: success,
        errorCount: errors,
        errorMessage: 'Pull Sync Failed: $e',
      );
    }

    return SyncResult(
      totalProcessed: success + errors,
      successCount: success,
      errorCount: errors,
    );
  }

  Future<List<Contact>> getAllContacts() => _dbHelper.getContacts();
}
