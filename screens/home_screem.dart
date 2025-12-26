import 'package:expense_tracker/models/expense_nodel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive/hive.dart';

// ignore: must_be_immutable
class ExpenseHomeScreen extends StatefulWidget {
  const ExpenseHomeScreen({super.key});

  @override
  State<ExpenseHomeScreen> createState() => _ExpenseHomeScreenState();
}

class _ExpenseHomeScreenState extends State<ExpenseHomeScreen> {
  // List<ExpenseModel> expenses = [
  //   ExpenseModel(title: "Groceries", amount: 250, date: DateTime.now()),
  //   ExpenseModel(title: "Dinner", amount: 500, date: DateTime.now()
  //   ),
  // ];

  final expenseBox = Hive.box<ExpenseModel>("expenses");
  List<ExpenseModel> get expenses => expenseBox.values.toList();

  double get totalExpense =>
      expenses.fold(0.0, (sum, item) => sum + item.amount);

    confirmDelete(index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Expense"),
        content: Text("Are you sure want to delete this Expense?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final expenseBox = Hive.box<ExpenseModel>("expenses");
              await expenseBox.deleteAt(index);
              Navigator.pop(context);
              setState(() {
                
              });
            },
            child: Text("Delete"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newExpense =
              await Navigator.pushNamed(context, "/add_expense_screen")
                  as ExpenseModel;

          setState(() {
            // expenses.add(newExpense);
            expenseBox.add(newExpense);
          });
        },
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
      ),
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: Text("Expense Tracker")),
      // body: Column(
      //   children: [
      //     ExpenseCard(title: "Groceries", date: "Oct 17, 2025", amount: 250.0),
      //     ExpenseCard(
      //       title: "Electricity Bill",
      //       date: "Jan 19, 2025",
      //       amount: 1200.0,
      //     ),
      //   ],
      // ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Total Expenses: \₹ $totalExpense",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];
                return ExpenseCard(
                  title: expense.title,
                  date: expense.date,
                  amount: expense.amount,
                  onDelete: () => confirmDelete(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ExpenseCard extends StatelessWidget {
  final String title;
  final DateTime? date;
  final double amount;
  final VoidCallback onDelete;

  const ExpenseCard({
    required this.title,
    required this.date,
    required this.amount,
    required this.onDelete,
    super.key,
  });

  String get formttedDate {
    return date == null
        ? "No Date"
        : DateFormat("MMM d, y").format(date!);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(30),
      elevation: 5,
      color: Colors.black,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title.length > 12
                      ? "${title.substring(0, 12)}..."
                      : title,
                  style: TextStyle(fontSize: 20,color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  formttedDate,
                  style: TextStyle(fontSize: 15, color: Colors.grey),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color.fromARGB(255, 255, 255, 255),
                ),
                borderRadius: BorderRadius.circular(5),
                color: Colors.white,
              ),
              margin: EdgeInsets.symmetric(vertical: 10),
              padding: EdgeInsets.all(3.0),
              child: Text(
                "\₹ ${amount.toString()}",
                style: TextStyle(
                  fontSize: 17,
                  backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                  color: const Color.fromARGB(255, 0, 0, 0),
                ),
              ),
            ),
            Container(
              child: IconButton(
                onPressed: onDelete,
                icon: Icon(Icons.delete, color: Colors.red,),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
