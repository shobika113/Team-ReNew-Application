import 'package:flutter/material.dart';
import '../theme/renew_style.dart';

class BirdEyeViewWidget extends StatelessWidget {
  const BirdEyeViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      decoration: RenewStyle.card,
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Text("BIRD VIEW", style: RenewStyle.label),
          const SizedBox(height: 6),
          Icon(Icons.navigation, size: 40, color: RenewStyle.primaryBlue),
          const SizedBox(height: 4),
          Text("Deviation: 0.4m", style: RenewStyle.label),
        ],
      ),
    );
  }
}
