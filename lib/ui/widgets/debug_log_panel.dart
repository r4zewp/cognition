
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/logging_service.dart';

class DebugLogPanel extends StatelessWidget {
  const DebugLogPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loggingService = Provider.of<LoggingService>(context);

    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.grey[200],
      height: 150,
      child: ListView.builder(
        itemCount: loggingService.logLines.length,
        itemBuilder: (context, index) {
          return Text(
            loggingService.logLines[index],
            style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
          );
        },
      ),
    );
  }
}
