import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transaction.dart';

class ApiService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<List<Transaction>> getTransactions() async {
    final response = await http.get(Uri.parse('$baseUrl/transactions'));

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((item) => Transaction.fromJson(item)).toList();
    } else {
      throw Exception("Failed to load transactions");
    }
  }

  Future<void> addTransaction(Map<String, dynamic> transaction) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions'),
      body: json.encode(transaction),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode != 201) {
      throw Exception("Failed to add transaction");
    }
  }

  Future<void> updateTransaction(
      int id, Map<String, dynamic> transaction) async {
    final response = await http.put(
      Uri.parse('$baseUrl/transactions/$id'),
      body: json.encode(transaction),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update transaction");
    }
  }

  Future<void> deleteTransaction(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/transactions/$id'));

    if (response.statusCode != 200) {
      throw Exception("Failed to delete transaction");
    }
  }
}
