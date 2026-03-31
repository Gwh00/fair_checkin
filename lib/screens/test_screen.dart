import 'package:flutter/material.dart';
import 'history_screen.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key, required this.title});

  final String title;

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  String locationText = 'No location.';


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
           mainAxisAlignment: MainAxisAlignment.center,
           crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Text(locationText, textAlign: TextAlign.center)),
            SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: MaterialButton(
                onPressed: (){},
                color: Colors.lightBlue,
                textColor: Colors.white,
                child: Text('Refresh Location'),
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: MaterialButton(
                onPressed: (){},
                color: Colors.lightBlue,
                textColor: Colors.white,
                child: Text('Check In'),
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: MaterialButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => HistoryScreen()),
                  );
                },
                color: Colors.lightBlue,
                textColor: Colors.white,
                child: Text('View History'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
