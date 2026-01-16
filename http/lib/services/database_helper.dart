import '../models/contact.dart';
import 'api_service.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  // Get all contacts from server
  Future<List<Contact>> getContacts() async {
    try {
      return await ApiService.getContacts();
    } catch (e) {
      throw Exception('Failed to get contacts: $e');
    }
  }

  // Get single contact by ID from server
  Future<Contact?> getContact(int id) async {
    try {
      return await ApiService.getContact(id);
    } catch (e) {
      throw Exception('Failed to get contact: $e');
    }
  }

  // Create new contact on server
  Future<void> insertContact(Contact contact) async {
    try {
      final createdContact = await ApiService.createContact(contact);
      contact.id = createdContact.id;
    } catch (e) {
      throw Exception('Failed to create contact: $e');
    }
  }

  // Update contact on server
  Future<void> updateContact(Contact contact) async {
    if (contact.id == null) {
      throw Exception('Contact ID cannot be null for update operation');
    }
    
    try {
      await ApiService.updateContact(contact);
    } catch (e) {
      throw Exception('Failed to update contact: $e');
    }
  }

  // Delete contact from server
  Future<void> deleteContact(int id) async {
    try {
      await ApiService.deleteContact(id);
    } catch (e) {
      throw Exception('Failed to delete contact: $e');
    }
  }
}
