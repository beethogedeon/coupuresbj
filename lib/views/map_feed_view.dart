import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/widgets/svg.dart';
import 'package:material_ui/material_ui.dart';

class MapFeedView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
      
        Svg('fake_map'),
      ],
    );
  }
}
