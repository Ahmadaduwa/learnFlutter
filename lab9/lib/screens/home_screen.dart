import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../repositories/contact_repository.dart';
import '../models/contact.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/company_service.dart'; // Lab 09: API Service
import 'package:firebase_core/firebase_core.dart'; // For Firebase.app()
import 'package:shared_preferences/shared_preferences.dart'; // Challenge: Auto-Import
import 'dart:async'; // For TimeoutException
import '../firebase_options.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = ContactRepository(); // เรียกใช้ Repository
  final _companyService = CompanyService(); // Lab 09: API Service
  List<Contact> contacts = [];
  List<Contact> _filteredContacts = []; // For search results
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<ConnectivityResult>? _subscription;
  bool _isLoadingFromAPI = false; // ป้องกันการโหลดซ้ำ
  bool _hasLoadedFromAPI = false; // ตรวจสอบว่าโหลดจาก API แล้วหรือยัง

  @override
  void initState() {
    super.initState();

    // 1. Load local data first (Fast UX)
    _refreshList();

    // 2. ดึงข้อมูลจาก API ทันทีตอนเข้าแอพ (Auto-load on startup)
    _loadDataFromAPI();

    // 3. Perform Background Sync
    _repository.syncData().then((_) {
      // Once sync is done, reload list to update status icons (Green/Grey)
      print("Auto-Sync Completed");
      _refreshList();
    });

    // 4. Listen for Network Changes (Auto-Sync when Back Online)
    _subscription = Connectivity().onConnectivityChanged.listen((
      ConnectivityResult result,
    ) {
      if (result != ConnectivityResult.none) {
        print("🌐 Network Restored: Auto-syncing...");
        _repository.syncData().then((result) {
          if (mounted && result.successCount > 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '✅ Auto-Sync: ${result.successCount} items synced.',
                ),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
            _refreshList();
          }
        });
      }
    });
  }

  /// ฟังก์ชันดึงข้อมูลจาก API ทันทีตอนเข้าแอพ
  Future<void> _loadDataFromAPI() async {
    // ป้องกันการโหลดซ้ำ
    if (_isLoadingFromAPI || _hasLoadedFromAPI) {
      print('⚠️ ข้ามการโหลด: กำลังโหลดอยู่หรือโหลดแล้ว');
      return;
    }

    // ตรวจสอบการเชื่อมต่ออินเทอร์เน็ต
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      print('⚠️ ไม่มีอินเทอร์เน็ต: ข้ามการโหลดจาก API');
      return;
    }

    setState(() {
      _isLoadingFromAPI = true;
    });

    try {
      print('📥 กำลังดึงข้อมูลจาก API...');
      
      // A. Fetch from API
      List<Contact> newContacts = await _companyService.fetchCompanyContacts();

      // B. Batch Add via Repository (Handles deduplication & saving)
      final result = await _repository.batchAddContacts(newContacts);
      final int importedCount = result['imported'] ?? 0;
      final int skippedCount = result['skipped'] ?? 0;

      // C. Refresh UI
      _refreshList();

      // D. Mark as loaded
      setState(() {
        _hasLoadedFromAPI = true;
      });

      print('✅ โหลดจาก API สำเร็จ: $importedCount รายการใหม่, ข้าม $skippedCount รายการซ้ำ');

      // E. Show success message (optional, แสดงเฉพาะเมื่อมีการ import)
      if (mounted && importedCount > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ โหลดข้อมูล: $importedCount รายการใหม่'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Error loading from API: $e');
      // ไม่แสดง error เพราะเป็นการโหลดอัตโนมัติ
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFromAPI = false;
        });
      }
    }
  }

  /// Challenge A: Auto-Import - Check if first run and auto-import data
  /// This runs in the background without blocking initState
  void _checkFirstRunAndImport() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstRun = prefs.getBool('isFirstRun') ?? true;

    if (isFirstRun) {
      // Check connectivity first
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        // If OFFLINE, DO NOT set isFirstRun=false.
        // Don't remember that we tried. Let it try again next time we are online.
        print('🚀 First run detected but OFFLINE. Skipping auto-import.');
        return;
      }

      print('🚀 First run detected! Auto-importing company directory...');
      await Future.delayed(
        const Duration(milliseconds: 500),
      ); // Wait for UI to settle
      await _importContacts(); // Await to ensure completion

      // Only set to false if we actually ran the import
      await prefs.setBool('isFirstRun', false);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _refreshList() async {
    final data = await _repository.getAllContacts();
    if (!mounted) return;
    
    setState(() {
      contacts = data;
      // Re-apply search filter if search is active
      if (_searchController.text.isNotEmpty) {
        // Manually filter without calling _runFilter to avoid nested setState
        List<Contact> results = contacts
            .where((c) => c.name.toLowerCase().contains(
                _searchController.text.toLowerCase()))
            .toList();
        _filteredContacts = results;
      } else {
        _filteredContacts = data;
      }
    });
  }

  /// Filter contacts based on search keyword
  void _runFilter(String keyword) {
    List<Contact> results = [];
    if (keyword.isEmpty) {
      results = contacts; // Show all if search is empty
    } else {
      results = contacts
          .where((c) => c.name.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    }
    // Only update UI if mounted to prevent setState after dispose
    if (mounted) {
      setState(() {
        _filteredContacts = results;
      });
    }
  }

  // Lab 09: Import contacts from company API
  // Challenge A & C: Deduplication and Offline Handling
  Future<void> _pullRefreshWithNewData() async {
    // ป้องกันการโหลดซ้ำ
    if (_isLoadingFromAPI) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ กำลังโหลดข้อมูลอยู่ กรุณารอสักครู่...'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    // 1. Check Internet Connection first
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ No Internet: Cannot refresh data.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoadingFromAPI = true;
    });

    try {
      print('📥 Pull-to-Refresh: Fetching new data from API...');
      
      // A. Fetch from API
      List<Contact> newContacts = await _companyService.fetchCompanyContacts();

      // B. Filter out duplicates (by name) - keep only unique names
      final existingNames = contacts.map((c) => c.name).toSet();
      List<Contact> uniqueContacts = newContacts
          .where((contact) => !existingNames.contains(contact.name))
          .toList();

      // C. Take only first 10 unique items
      List<Contact> limitedContacts = uniqueContacts.take(10).toList();

      // D. Batch Add via Repository
      if (limitedContacts.isNotEmpty) {
        final result = await _repository.batchAddContacts(limitedContacts);
        final int importedCount = result['imported'] ?? 0;
        final int skippedCount = result['skipped'] ?? 0;

        // E. Refresh UI
        _refreshList();

        // F. Show success message
        if (mounted) {
          String message = importedCount > 0
              ? '✅ Pulled $importedCount new contact${importedCount != 1 ? 's' : ''}'
              : '📋 No new contacts available';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              duration: const Duration(seconds: 3),
              backgroundColor: importedCount > 0 ? Colors.green : Colors.blue,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('📋 No new contacts to pull'),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.blue,
            ),
          );
        }
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        String errorMsg = '❌ Pull Failed: $e';
        if (e.toString().contains('SocketException')) {
          errorMsg = '❌ Network Error: Cannot connect to server.';
        } else if (e.toString().contains('404')) {
          errorMsg = '❌ API Error: Endpoint not found (404).';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFromAPI = false;
        });
      }
    }
  }

  // Lab 09: Import contacts from company API
  // Challenge A & C: Deduplication and Offline Handling
  Future<void> _importContacts({bool fromPullRefresh = false}) async {
    // ป้องกันการโหลดซ้ำ
    if (_isLoadingFromAPI) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ กำลังโหลดข้อมูลอยู่ กรุณารอสักครู่...'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    // 1. Check Internet Connection first
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ No Internet: Cannot import company directory.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return; // Stop here "Don't remember / Don't try"
    }

    setState(() {
      _isLoadingFromAPI = true;
    });

    try {
      if (!fromPullRefresh) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📥 Downloading company directory...'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // A. Fetch from API
      List<Contact> newContacts = await _companyService.fetchCompanyContacts();

      // B. Batch Add via Repository (Handles deduplication & saving)
      final result = await _repository.batchAddContacts(newContacts);
      final int importedCount = result['imported'] ?? 0;
      final int skippedCount = result['skipped'] ?? 0;

      // C. Refresh UI
      _refreshList();

      // D. Mark as loaded
      setState(() {
        _hasLoadedFromAPI = true;
      });

      // E. Show success message
      if (mounted) {
        String message = importedCount > 0
            ? '✅ Imported $importedCount contact${importedCount != 1 ? 's' : ''} (skipped $skippedCount duplicate${skippedCount != 1 ? 's' : ''})'
            : '📋 All contacts already imported!';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
            backgroundColor: importedCount > 0 ? Colors.green : Colors.blue,
          ),
        );
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        // Customize error message for better UX
        String errorMsg = '❌ Import Failed: $e';
        if (e.toString().contains('SocketException')) {
          errorMsg = '❌ Network Error: Cannot connect to company server.';
        } else if (e.toString().contains('404')) {
          errorMsg = '❌ API Error: Endpoint not found (404).';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _importContacts(),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingFromAPI = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline-First Contact'),
        actions: [
          // Lab 09: Import from API Button
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Import Company Directory',
            onPressed: _importContacts,
          ),
          // Test Connection Button
          IconButton(
            icon: const Icon(Icons.wifi_tethering),
            tooltip: 'Test Firebase Connection',
            onPressed: () async {
              print('🔗 Testing Firebase Connection...');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('⏳ Testing connection...'),
                  duration: Duration(seconds: 5),
                ),
              );
              try {
                // Use explicit connection URL to fix region mismatch
                final db = FirebaseDatabase.instanceFor(
                  app: Firebase.app(),
                  databaseURL:
                      DefaultFirebaseOptions.currentPlatform.databaseURL,
                ).ref();

                // Test 1: Try to read data (simpler than write)
                print('📖 Attempting to read from Firebase...');
                final snapshot = await db
                    .child('test')
                    .get()
                    .timeout(
                      const Duration(seconds: 5),
                      onTimeout: () => throw TimeoutException(
                        'Firebase connection timeout after 5 seconds',
                      ),
                    );

                print(
                  '✅ Firebase Read Successful! Data exists: ${snapshot.exists}',
                );

                // Test 2: Try to write data
                print('✍️ Attempting to write to Firebase...');
                await db
                    .child('test/connection')
                    .set({
                      'status': 'connected',
                      'timestamp': DateTime.now().toIso8601String(),
                    })
                    .timeout(
                      const Duration(seconds: 5),
                      onTimeout: () => throw TimeoutException(
                        'Firebase write timeout after 5 seconds',
                      ),
                    );

                if (mounted) {
                  print('✅ Firebase Connection Successful!');
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Firebase Connected! Read & Write OK'),
                      duration: Duration(seconds: 3),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } on TimeoutException catch (e) {
                print('⏱️ Timeout Error: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('⏱️ Connection Timeout: $e'),
                      duration: const Duration(seconds: 4),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              } catch (e) {
                print('❌ Firebase Connection Failed: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Failed: $e'),
                      duration: const Duration(seconds: 4),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          // ปุ่ม Sync Manual
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔄 Syncing data...')),
              );

              final result = await _repository.syncData();
              _refreshList(); // โหลดข้อมูลใหม่เพื่ออัปเดตสถานะไอคอน

              if (mounted) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                if (result.hasError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '⚠️ Sync Completed with Errors: ${result.errorCount} failed. ${result.errorMessage ?? ""}',
                      ),
                      backgroundColor: Colors.orange,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                } else if (result.successCount > 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Sync Success: ${result.successCount} items updated.',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ All data is up to date.'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
      // Exercise 3: Search Functionality with Column Layout
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _runFilter('');
                          setState(() {}); // Rebuild to hide clear button
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                _runFilter(value);
                setState(() {}); // Rebuild to show/hide clear button
              },
            ),
          ),
          // List with Pull-to-Refresh (Challenge C: Pull-to-Import)
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                // Pull-to-Refresh Logic:
                // 1. Fetch 10 new items from API without duplicates
                await _pullRefreshWithNewData();

                // 2. Reload data from SQLite to update UI (Green/Grey icons)
                _refreshList();
              },
              child: _filteredContacts.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'No contacts found. Tap + to add one.'
                            : 'No contacts match your search.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredContacts.length,
                      itemBuilder: (ctx, index) {
                        final contact = _filteredContacts[index];

                        // Exercise 1: Swipe to Delete
                        return Dismissible(
                          key: Key(
                            contact.id.toString(),
                          ), // Unique Key is required
                          direction: DismissDirection
                              .endToStart, // Swipe right to left
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            // Show confirmation dialog before deleting
                            return await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Delete Contact'),
                                      content: Text(
                                        'Are you sure you want to delete ${contact.name}?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    );
                                  },
                                ) ??
                                false;
                          },
                          onDismissed: (direction) async {
                            // 1. Delete from Repository (SQLite + Firebase)
                            await _repository.deleteContact(contact);

                            // 2. Remove from both lists immediately
                            if (mounted) {
                              setState(() {
                                contacts.removeWhere((c) => c.id == contact.id);
                                _filteredContacts.removeWhere(
                                  (c) => c.id == contact.id,
                                );
                              });
                            }

                            // 3. Show feedback
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${contact.name} deleted'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          child: ListTile(
                            title: Text(contact.name),
                            subtitle: Text(contact.phoneNumber),
                            // แสดงสถานะ: เขียว=Syncแล้ว, เทา=รอSync
                            trailing: Icon(
                              Icons.cloud_done,
                              color: contact.isSynced == 1
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/view_person',
                                arguments: contact,
                              ).then((_) => _refreshList());
                            },
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/add_person',
          ).then((_) => _refreshList());
        },
      ),
    );
  }
}
