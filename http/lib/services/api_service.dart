import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact.dart';

class ApiService {
  // Change this to your server IP address if testing on physical device
  // For Android emulator use: 10.0.2.2
  // For iOS simulator use: localhost or 127.0.0.1
  static const String baseUrl = 'http://localhost:5000/api';
  
  // Health check
  static Future<bool> healthCheck() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Get all contacts
  static Future<List<Contact>> getContacts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/contacts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          final List<dynamic> contactsJson = jsonData['data'];
          return contactsJson.map((json) => Contact.fromMap(json)).toList();
        }
      }
      throw Exception('Failed to load contacts: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching contacts: $e');
    }
  }

  // Get single contact
  static Future<Contact?> getContact(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/contacts/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Contact.fromMap(jsonData['data']);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching contact: $e');
    }
  }

  // Create new contact
  static Future<Contact> createContact(Contact contact) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/contacts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(contact.toMap(withoutId: true)),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Contact.fromMap(jsonData['data']);
        }
      }
      throw Exception('Failed to create contact: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error creating contact: $e');
    }
  }

  // Update contact
  static Future<Contact> updateContact(Contact contact) async {
    if (contact.id == null) {
      throw Exception('Contact ID cannot be null');
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/contacts/${contact.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(contact.toMap(withoutId: true)),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Contact.fromMap(jsonData['data']);
        }
      }
      throw Exception('Failed to update contact: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error updating contact: $e');
    }
  }

  // Delete contact
  static Future<void> deleteContact(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/contacts/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return;
        }
      }
      throw Exception('Failed to delete contact: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error deleting contact: $e');
    }
  }
}
