import 'package:material_ui/material_ui.dart';

import 'active_out/active_out_landscape.dart';
import 'active_out/active_out_portrait.dart';

/// Active Out (FR07). Picks which class to use from the orientation.
class ActiveOutView extends StatelessWidget {
  const ActiveOutView({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaQuery.orientationOf(context) == Orientation.landscape
        ? const ActiveOutLandscape()
        : const ActiveOutPortrait();
  }
}
