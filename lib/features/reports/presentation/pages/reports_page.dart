import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:nexflow/core/widgets/main_background.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return MainBackground(
        child: CupertinoPageScaffold(
          backgroundColor: Colors.transparent,
          navigationBar: const CupertinoNavigationBar(
            middle: Text('Hisobotlar'),
            backgroundColor: Colors.transparent,
            border: null,
          ),
          child: _buildBody(),
        ),
      );
    }

    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Hisobotlar'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: const Color(0xFF1A237E),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Platform.isIOS ? CupertinoIcons.doc_text : Icons.description_outlined,
            size: 80,
            color: const Color(0xFF1A237E).withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hisobotlar bo\'limi tez kunda...',
            style: TextStyle(fontSize: 18, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
