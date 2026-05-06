import 'package:flutter/material.dart';
import '../widgets/quick_add/quick_add_bottom_sheet.dart';

class QuickAddPage extends StatelessWidget {
  const QuickAddPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(child: QuickAddBottomSheet(useDraggableSheet: false)),
    );
  }
}
