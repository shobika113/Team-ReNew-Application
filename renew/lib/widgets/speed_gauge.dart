import 'package:flutter/material.dart';
import '../theme/renew_style.dart';

class SpeedGaugeWidget extends StatelessWidget {
  final double speed;
  final bool accelerating;

  const SpeedGaugeWidget({
    super.key,
    required this.speed,
    this.accelerating = true,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon = accelerating ? Icons.arrow_upward : Icons.arrow_downward;
    Color iconColor = accelerating ? RenewStyle.greenOK : RenewStyle.danger;

    return Container(
      decoration: null,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("SPEED", style: RenewStyle.label),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  speed.toStringAsFixed(0),
                  style: RenewStyle.valueLarge.copyWith(fontSize: 26),
                ),
                const SizedBox(width: 4),
                Text("km/h", style: RenewStyle.label),
                const SizedBox(width: 6),
                Icon(icon, size: 20, color: iconColor),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
