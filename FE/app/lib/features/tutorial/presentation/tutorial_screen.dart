import 'package:flutter/material.dart';

class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = const [
      'Nhan Bat dau de khoi dong man choi 30s.',
      'Cham vao khu rung de thu thap nang luong va tang diem.',
      'Combo tang neu ban cham lien tuc; dung tay se mat nhiet.',
      'Ket thuc man choi se tinh diem va day len leaderboard.',
      'Ban co the tat/bat am thanh va thu nghiem che do toi/sang cua he dieu hanh.',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Huong dan')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: steps.length,
        itemBuilder: (context, index) {
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(steps[index]),
            ),
          );
        },
      ),
    );
  }
}
