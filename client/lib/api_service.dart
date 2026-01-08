import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'todo_model.dart';

class ApiService {
  // Use http://localhost:3000 for Web/iOS Simulator, and http://10.0.2.2:3000 for Android Emulator
  // Note: For real Android devices, you must use your machine's LAN IP address.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/todos'; // Web
    }
    
    if (defaultTargetPlatform == TargetPlatform.android) {
      // For Physical Device, use your computer's LAN IP: 10.98.92.202
      // For Emulator, 10.0.2.2 usually works but LAN IP works too if on same wifi.
      return 'http://10.98.92.202:3000/todos'; 
    }
    
    return 'http://localhost:3000/todos'; // iOS Simulator, Desktop
  } 

  Future<List<Todo>> getTodos() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Todo.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load todos');
    }
  }

  Future<Todo> createTodo(String title, String description) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "description": description,
      }),
    );
    if (response.statusCode == 201) {
      return Todo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create todo');
    }
  }

  Future<Todo> updateTodo(String id, String? title, String? description, bool? isCompleted) async {
    final Map<String, dynamic> data = {};
    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (isCompleted != null) data['isCompleted'] = isCompleted;

    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
    if (response.statusCode == 200) {
      return Todo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update todo');
    }
  }

  Future<void> deleteTodo(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) { // Some APIs return 204 No Content
        if (response.statusCode == 204) return;
        // Depending on backend implementation, if it returns 200 JSON
      throw Exception('Failed to delete todo');
    }
  }
}
