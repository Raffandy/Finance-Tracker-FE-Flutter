import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() => runApp(ExpenseTrackerApp());

class ExpenseTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      home: ExpenseTracker(),
    );
  }
}

class ExpenseTracker extends StatefulWidget {
  @override
  _ExpenseTrackerState createState() => _ExpenseTrackerState();
}

class _ExpenseTrackerState extends State<ExpenseTracker> {
  final String apiUrl = 'http://127.0.0.1:8000/api/expenses';
  List expenses = [];

  @override
  void initState() {
    super.initState();
    fetchExpenses();
  }

  fetchExpenses() async {
    var result = await http.get(Uri.parse(apiUrl));
    List data = json.decode(result.body);

    setState(() {
      expenses = data.map((expense) {
        return {
          'id': expense['id'],
          'title': expense['title'],
          'amount': double.tryParse(expense['amount'].toString()) ?? 0.0,
          'updated_at': expense['updated_at'],
        };
      }).toList();
    });
  }

  addExpense(Map expense) async {
    var result = await http.post(Uri.parse(apiUrl),
        body: json.encode(expense),
        headers: {"Content-Type": "application/json"});
    if (result.statusCode == 201) fetchExpenses();
  }

  deleteExpense(int id) async {
    await http.delete(Uri.parse('$apiUrl/$id'));
    fetchExpenses();
  }

  editExpense(Map expense, int id) async {
    await http.put(Uri.parse('$apiUrl/$id'),
        body: json.encode(expense),
        headers: {"Content-Type": "application/json"});
    fetchExpenses();
  }

  String formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'id', symbol: 'Rp').format(amount);
  }

  String formatDate(String date) {
    // Menggunakan intl untuk memformat tanggal
    return DateFormat('dd-MM-yyyy HH:mm').format(DateTime.parse(date));
  }

  double getTotalExpense() {
    return expenses.fold(0, (sum, expense) => sum + expense['amount']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expense Tracker'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                'Total: ${formatCurrency(getTotalExpense())}',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(expenses[index]['title']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatCurrency(expenses[index]['amount'])),
                Text(
                  '${formatDate(expenses[index]['updated_at'])}',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    final titleController =
                        TextEditingController(text: expenses[index]['title']);
                    final amountController = TextEditingController(
                        text: expenses[index]['amount'].toString());

                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Edit Expense'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: titleController,
                                decoration: InputDecoration(labelText: 'Title'),
                              ),
                              TextField(
                                controller: amountController,
                                decoration:
                                    InputDecoration(labelText: 'Amount'),
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              child: Text('Cancel'),
                              onPressed: () => Navigator.pop(context),
                            ),
                            TextButton(
                              child: Text('Save'),
                              onPressed: () {
                                editExpense({
                                  'title': titleController.text,
                                  'amount': double.parse(amountController.text)
                                }, expenses[index]['id']);
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => deleteExpense(expenses[index]['id']),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              final titleController = TextEditingController();
              final amountController = TextEditingController();

              return AlertDialog(
                title: Text('Add Expense'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: 'Title'),
                    ),
                    TextField(
                      controller: amountController,
                      decoration: InputDecoration(labelText: 'Amount'),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () => Navigator.pop(context),
                  ),
                  TextButton(
                    child: Text('Add'),
                    onPressed: () {
                      addExpense({
                        'title': titleController.text,
                        'amount': double.parse(amountController.text)
                      });
                      Navigator.pop(context);
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
