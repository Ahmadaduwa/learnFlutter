# Pull-to-Refresh Flow Diagram & Usage Guide

## 🔄 Flow Diagram

```
┌─────────────────────────────────────────┐
│   User Swipes Down (Pull-to-Refresh)   │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Check Internet Connection              │
├─────────────────────────────────────────┤
│  No → Show ⚠️ Error & Exit              │
│  Yes → Continue                         │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Fetch All Data from API                │
│  (JSONPlaceholder /users)               │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Create Set of Existing Names           │
│  (e.g., {"Alice", "Bob", "Charlie"})   │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Filter Out Duplicates                  │
│  Keep only new names not in existing set│
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Limit to First 10 Unique Items         │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Add to Database via Repository         │
│  (SQLite + Firebase Sync)               │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Refresh UI                             │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│  Show Success Message                   │
│  ✅ "Pulled X new contacts"             │
│  or 📋 "No new contacts to pull"        │
└─────────────────────────────────────────┘
```

## 🎯 Usage Scenarios

### Scenario 1: Fresh Start
```
Step 1: Open app (empty contact list)
Step 2: Pull down (swipe down on list)
Step 3: App fetches ~10 users from API
Step 4: All 10 added successfully
Step 5: Message: ✅ Pulled 10 new contacts
Step 6: List now shows 10 contacts
```

### Scenario 2: Pull Again (Duplicates Present)
```
Step 1: Pull down (list has 10 contacts)
Step 2: API returns same 10 users + 1 new
Step 3: App filters out the 10 duplicates
Step 4: Only 1 new user added
Step 5: Message: ✅ Pulled 1 new contact
Step 6: List now shows 11 contacts
```

### Scenario 3: No New Data Available
```
Step 1: Pull down (list has 10 contacts)
Step 2: API returns same 10 users (no new)
Step 3: App filters all as duplicates
Step 4: Nothing to add
Step 5: Message: 📋 No new contacts to pull
Step 6: List unchanged (still 10 contacts)
```

### Scenario 4: Offline Pull
```
Step 1: Pull down (no internet connection)
Step 2: App detects no connectivity
Step 3: Pull-to-refresh stops
Step 4: Message: ⚠️ No Internet: Cannot refresh data.
Step 5: List unchanged
```

## 💻 Code Walkthrough

### Step A: Fetch from API
```dart
List<Contact> newContacts = await _companyService.fetchCompanyContacts();
```
- Calls CompanyService.fetchCompanyContacts()
- Returns all ~10 users from JSONPlaceholder

### Step B: Get Existing Names
```dart
final existingNames = contacts.map((c) => c.name).toSet();
```
- Creates a Set for fast O(1) lookup
- Example: `{"Alice", "Bob", "Charlie"}`

### Step C: Filter Duplicates
```dart
List<Contact> uniqueContacts = newContacts
    .where((contact) => !existingNames.contains(contact.name))
    .toList();
```
- Keeps only contacts NOT in existingNames
- Example: If API returns {"Alice", "Bob", "David"}
  - Result: {"David"} (only new names)

### Step D: Limit to 10
```dart
List<Contact> limitedContacts = uniqueContacts.take(10).toList();
```
- Takes maximum first 10 from filtered list
- If fewer than 10 available, takes what exists

### Step E: Add to Database
```dart
final result = await _repository.batchAddContacts(limitedContacts);
```
- Uses existing batch add logic
- Handles deduplication again at DB level
- Returns: `{'imported': 5, 'skipped': 0}`

### Step F: Refresh UI & Show Message
```dart
_refreshList(); // Reload from SQLite
// Show snackbar with results
```

## 🔍 Deduplication Example

**Existing Contacts:**
- ID: 1, Name: "Alice Johnson"
- ID: 2, Name: "Bob Smith"
- ID: 3, Name: "Charlie Brown"

**API Returns (simulated):**
- Name: "Alice Johnson" ← DUPLICATE
- Name: "David Lee" ← NEW ✓
- Name: "Eve Davis" ← NEW ✓
- Name: "Bob Smith" ← DUPLICATE
- Name: "Frank Miller" ← NEW ✓

**After Filtering:**
- Added: David Lee, Eve Davis, Frank Miller (3 new)
- Skipped: Alice Johnson, Bob Smith (2 duplicates)

**Result Message:**
✅ Pulled 3 new contacts

## ⚙️ Configuration

If you want to change the limit from 10 to another number:

**File:** `lib/screens/home_screen.dart`
**Line:** ~237
**Current:** `List<Contact> limitedContacts = uniqueContacts.take(10).toList();`
**Change to:** `List<Contact> limitedContacts = uniqueContacts.take(20).toList();` (for 20 limit)

## 📊 Performance Notes

- **Time Complexity**: O(n) where n = number of API results
  - API fetch: O(n)
  - Building existing names set: O(m) where m = existing contacts
  - Filtering: O(n)
  - Taking 10: O(1)
  
- **Space Complexity**: O(k) where k ≤ 10 (limited contacts)
  - Set for existing names: O(m)
  - Filtered unique list: O(n) at most

## 🐛 Troubleshooting

### Issue: Pull-to-refresh doesn't work
**Solution:** Check internet connection and API availability

### Issue: Duplicates still being added
**Solution:** Check that Contact model's name field matches exactly (case-sensitive)

### Issue: Less than expected items added
**Solution:** Check if duplicates exist - the app correctly filters them out

### Issue: Error message shows but nothing is added
**Solution:** Check Firebase/SQLite connectivity and check logs

## 🔗 Related Code Files

- Main Implementation: [`lib/screens/home_screen.dart`](lib/screens/home_screen.dart)
- API Service: [`lib/services/company_service.dart`](lib/services/company_service.dart)
- Repository: [`lib/repositories/contact_repository.dart`](lib/repositories/contact_repository.dart)
- Database Helper: [`lib/helpers/database_helper.dart`](lib/helpers/database_helper.dart)
