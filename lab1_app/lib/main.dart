import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'auth/auth_service.dart';
import 'firebase_options.dart';
import 'models/bank_account.dart';
import 'models/book.dart';
import 'models/library.dart';
import 'models/magazine.dart';
import 'models/user.dart';
import 'router/app_router.dart';
import 'todos/bloc/todo_bloc.dart';
import 'todos/bloc/todo_event.dart';
import 'todos/todo_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AuthService.initializeGoogle();

  runApp(
    BlocProvider(
      create: (_) => TodoBloc(
        TodoRepository(
          Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com')),
        ),
      )..add(LoadTodos()),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ADMD Lab 6',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: appRouter,
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  late final List<User> users;
  late final List<BankAccount> accounts;
  late final Library library;

  @override
  void initState() {
    super.initState();

    final user1 = User(name: 'Alex');
    final user2 = User(name: 'Maria', age: 22, email: 'maria@example.com');
    final user3 = User(name: 'Dan', email: 'dan@company.ro');
    users = [user1, user2, user3];

    final acc1 = BankAccount(
      holderName: 'Ion Popescu',
      bankBranch: 'Bucharest, Sector 1',
    );
    acc1.initializeAccount('RO49INGB0000999912345678');

    final acc2 = BankAccount(
      holderName: 'Elena Dumitru',
    );
    accounts = [acc1, acc2];

    library = Library();
    final book1 = Book(
      title: 'Clean Code',
      author: 'Robert C. Martin',
      pageCount: 464,
      isbn: '978-0132350884',
    );
    final book2 = Book(title: 'Dart Apprentice');
    final mag1 = Magazine(
      title: 'IEEE Software',
      publisher: 'IEEE Computer Society',
      issueNumber: 142,
    );

    library.addItem(book1);
    library.addItem(book2);
    library.addItem(mag1);

    library.borrowItem(book1, user2);
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.checklist),
            tooltip: 'Todos',
            onPressed: () => context.push('/todos'),
          ),
          IconButton(
            icon: const Icon(Icons.wifi_tethering),
            tooltip: 'Live WebSocket',
            onPressed: () => context.push('/live'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  ...users.map((u) => ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(u.name),
                        subtitle: Text(
                          'Age: ${u.getDisplayAge()} | Email: ${u.email ?? "Not provided"}',
                        ),
                      )),
                  const Divider(),
                  ...accounts.map((a) => ListTile(
                        leading: const Icon(Icons.account_balance),
                        title: Text('${a.holderName} (${a.displayAccountNumber})'),
                        subtitle: Text(
                          'Branch: ${a.bankBranch ?? "N/A"} | Balance: \$${a.balance.toStringAsFixed(2)}',
                        ),
                      )),
                  const Divider(),
                  ...library.items.map((item) {
                    final isBorrowed = item.borrower != null;
                    return ListTile(
                      leading: Icon(item is Book ? Icons.book : Icons.newspaper),
                      title: Text(item.title),
                      subtitle: Text(
                        'Author: ${item.author ?? "Unknown"} | '
                        'Status: ${isBorrowed ? "Borrowed by ${item.borrower?.name ?? 'Unknown'}" : "Available"}',
                      ),
                      trailing: Text(
                        isBorrowed ? 'Checked out' : 'In Library',
                        style: TextStyle(
                          color: isBorrowed ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}