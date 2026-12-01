import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/featured_door_style.dart';

/// Foco colgado sobre la persiana, con su cono de luz.
class DoorLamp extends StatelessWidget {
  const DoorLamp({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 34,
    width: double.infinity,
    child: Center(
      child: Container(
        width: 110,
        height: 24,
        decoration: BoxDecoration(
          color: FeaturedDoorStyle.lamp,
          border: Border.all(color: FeaturedDoorStyle.frame, width: 3),
          boxShadow: const [
            BoxShadow(
              color: FeaturedDoorStyle.lampGlow,
              blurRadius: 36,
              spreadRadius: 6,
            ),
          ],
        ),
      ),
    ),
  );
}
