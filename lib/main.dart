import 'package:expenses/components/chart.dart';
import 'package:expenses/components/transaction_form.dart';
import 'package:expenses/components/transactiion_list.dart';
import 'package:expenses/models/transaction.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

main() => runApp(ExpensesApp());

class ExpensesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MyHomePage(),
      theme: ThemeData(
        primaryColor: Color.fromARGB(255, 0, 63, 114),
        fontFamily: 'Quicksand',
        textTheme: ThemeData.light().textTheme.copyWith(
          titleLarge: TextStyle(
            fontFamily: 'OpenSans',
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        appBarTheme: AppBarTheme(
          titleTextStyle: TextStyle(
            fontFamily: 'OpenSans',
            fontSize: 24,
            color: Colors.amber,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Transaction> _transactions = [];
  bool _showGraphic = false;

  _openTrasactionFormModal(BuildContext contex) {
    showModalBottomSheet(
      context: contex,
      builder: (_) {
        return TransactionForm(_addTransaction);
      },
    );
  }

  List<Transaction> get _recentTransactions {
    return _transactions.where((tr) {
      return tr.date.isAfter(DateTime.now().subtract(Duration(days: 7)));
    }).toList();
  }

  _addTransaction(String title, double value, DateTime date) {
    final newTransaction = Transaction(
      id: Random().nextDouble().toString(),
      title: title,
      value: value,
      date: date,
    );

    setState(() {
      _transactions.add(newTransaction);
    });

    Navigator.of(context).pop();
  }

  _deleteTransaction(String id) {
    setState(() {
      _transactions.removeWhere((tr) {
        return tr.id == id;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isLandScale =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final appBar = AppBar(
      title: Text("Dispesas Pessoais"),
      backgroundColor: Theme.of(context).primaryColor,
      actions: <Widget>[
        if (isLandScale)
          IconButton(
            onPressed: () {
              setState(() {
                _showGraphic = !_showGraphic;
              });
            },
            icon: Icon(_showGraphic ? Icons.list : Icons.pie_chart),
            color: const Color.fromARGB(255, 216, 174, 21),
          ),
      ],
    );

    final avaibleHeight =
        MediaQuery.of(context).size.height -
        appBar.preferredSize.height -
        MediaQuery.of(context).padding.top;
    return Scaffold(
      appBar: appBar,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (isLandScale)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // Text("Exibir Grafico"),
                  // Switch(
                  //   value: _showGraphic,
                  //   onChanged: (value) {
                  //     setState(() {
                  //       _showGraphic = value;
                  //     });
                  //   },
                  // ),
                ],
              ),
            if (_showGraphic || !isLandScale)
              Container(
                height: avaibleHeight * (isLandScale ? 0.7 : 0.3),
                child: Chart(_recentTransactions),
              ),
            if (!_showGraphic || !isLandScale)
              Container(
                height: avaibleHeight * 0.7,
                child: TransactionList(_transactions, _deleteTransaction),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTrasactionFormModal(context),
        child: Icon(Icons.add, color: Colors.amber),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
