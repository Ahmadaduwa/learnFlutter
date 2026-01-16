// Lab 09: Hybrid Data Management (API to SQLite)
// CompanyService: Fetches employee data from external API (JSONPlaceholder)
// and converts it to Contact objects for local storage

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact.dart';

class CompanyService {
  // Fetch employee data from JSONPlaceholder API
  // JSONPlaceholder simulates a company's legacy server
  Future<List<Contact>> fetchCompanyContacts() async {
    final uri = Uri.https('jsonplaceholder.typicode.com', '/users');
    
    // We must use a browser-like User-Agent to avoid 403 Forbidden errors
    final headers = {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
    };

    try {
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        // Parse JSON array from API
        List<dynamic> list = jsonDecode(response.body);
        
        // Convert the raw JSON list into a List of Contact objects
        // Each JSON object has fields like 'name', 'phone', 'email', 'username'
        // We only care about 'name' and 'phone' for our Contact model
        return list.map((json) => Contact.fromApi(json)).toList();
      } else {
        throw Exception(
          'Failed to load company contacts. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
