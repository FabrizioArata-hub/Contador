import 'dart:isolate';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contador Mejorado',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CounterPage(),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _counter = 0;
  bool _isRunning = false;
  Isolate? _isolate;
  ReceivePort? _receivePort;

  static void contadorIsolate(SendPort sendPort) {
    int value = 0;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      value++;
      sendPort.send(value);
      return true;
    });
  }

  Future<void> _startCounter() async {
    if (_isolate != null) return;
    _receivePort = ReceivePort();
    _isolate = await Isolate.spawn(contadorIsolate, _receivePort!.sendPort);
    _receivePort!.listen((message) {
      setState(() {
        _counter = message as int;
      });
    });
    setState(() {
      _isRunning = true;
    });
  }

  void _stopCounter() {
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _receivePort?.close();
    _receivePort = null;
    setState(() {
      _isRunning = false;
    });
  }

  void _resetCounter() {
    setState(() {
      _counter = 0;
    });
  }

  void _increment() {
    setState(() {
      _counter++;
    });
  }

  void _decrement() {
    setState(() {
      _counter--;
    });
  }

  @override
  void dispose() {
    _stopCounter();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contador Mejorado")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Valor: $_counter',
              style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              _isRunning ? "Estado: Corriendo ⏳" : "Estado: Detenido ⏹️",
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            // ✅ Botones organizados en fila
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: _startCounter, child: const Text("▶ Iniciar")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _stopCounter, child: const Text("⏹ Detener")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _resetCounter, child: const Text("🔄 Reset")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _increment, child: const Text("➕ +1")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _decrement, child: const Text("➖ -1")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
