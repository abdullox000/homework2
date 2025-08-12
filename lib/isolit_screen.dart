import 'dart:async';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

class IsolitScreen extends StatefulWidget {
  const IsolitScreen({super.key});

  @override
  State<IsolitScreen> createState() => _IsolitScreenState();
}

class _IsolitScreenState extends State<IsolitScreen> {
  final TextEditingController _controller = TextEditingController();
  List<int> randomNumbers = [];
  bool isLoading = false;

  Future<void> _generateNumbers() async {
    if (_controller.text.isEmpty) return;
    final int maxNumber = int.parse(_controller.text);

    setState(() {
      isLoading = true;
      randomNumbers.clear();
    });

    final receivePort = ReceivePort();
    await Isolate.spawn(_numberWorker, [receivePort.sendPort, maxNumber]);

    final result = await receivePort.first as List<int>;

    setState(() {
      randomNumbers = result;
      isLoading = false;
    });
  }

  static void _numberWorker(List<dynamic> args) {
    SendPort sendPort = args[0];
    int maxNumber = args[1];

    final allNumbers = List.generate(maxNumber, (index) => index + 1)..shuffle();
    final result = allNumbers.take(10).toList();

    Future.delayed(const Duration(milliseconds: 500), () {
      sendPort.send(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Isolate Random Numbers")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Son kiriting",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _generateNumbers,
              child: const Text("Generate"),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              Lottie.asset('assets/Counting to number three.json'), 
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: randomNumbers.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      randomNumbers[index].toString(),
                      style: const TextStyle(fontSize: 18),
                    ),
                  );
                },
              ),
            ),
            Lottie.asset("assets/Flutter Logo.json")
          ],
        ),
      ),
    );
  }
}
