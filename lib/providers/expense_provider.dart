import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/db_helper.dart';

class ExpenseProvider with ChangeNotifier {
  final List<Expense> _expenses = [];
  int? _userId;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  /// Called after sign-in / sign-up to load the user's expenses.
  Future<void> loadExpenses({required int userId}) async {
    _userId = userId;
    final list = await DBHelper.instance.getExpenses(userId: userId);
    _expenses.clear();
    _expenses.addAll(list);
    notifyListeners();
  }

  /// Clears in-memory data on sign-out.
  void clearExpenses() {
    _expenses.clear();
    _userId = null;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    if (_userId == null) return;
    final saved =
        await DBHelper.instance.insertExpense(expense, userId: _userId!);
    _expenses.insert(0, saved);
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    await DBHelper.instance.updateExpense(expense);
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      notifyListeners();
    }
  }

  Future<void> deleteExpense(int id) async {
    await DBHelper.instance.deleteExpense(id);
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
