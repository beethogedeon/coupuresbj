import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/services/outage_service.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/widgets/app_bottom_sheet.dart';

class ReportBottomSheet extends StatefulWidget {
  const ReportBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context,
      title: 'Signaler une coupure',
      subtitle: 'Aidez vos voisins à savoir ce qui se passe',
      child: const ReportBottomSheet(),
    );
  }

  @override
  State<ReportBottomSheet> createState() => _ReportBottomSheetState();
}

class _ReportBottomSheetState extends State<ReportBottomSheet> {
  final _selectedType = OutageType.electricite.rx;
  late final _selectedZone = OutageStore.instance.currentZone.value.rx;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    OutageController.instance.addReport(
      type: _selectedType.value,
      zone: _selectedZone.value,
      note: _noteController.text,
    );
    context.back();
  }

  @override
  Widget build(BuildContext context) {
    final currentZone = OutageStore.instance.currentZone.value;

    return [
      "Qu'est-ce qui est coupé ?".styledText(
        TS.w500.size(12.sf).col(AppTheme.slate),
      ),
      8.autoGap,
      Rxb(() {
        final type = _selectedType.value;
        return [
          _TypeOptionCard(
            icon: 'bolt',
            title: 'Électricité',
            subtitle: 'SBEE',
            selected: type == OutageType.electricite,
            onTap: () => _selectedType.set(OutageType.electricite),
          ).expanded(),
          _TypeOptionCard(
            icon: 'droplet',
            title: 'Eau',
            subtitle: 'SONEB',
            selected: type == OutageType.eau,
            onTap: () => _selectedType.set(OutageType.eau),
          ).expanded(),
        ].row(spacing: 10.sx);
      }),
      16.autoGap,
      'Quartier / Zone précise'.styledText(
        TS.w500.size(12.sf).col(AppTheme.slate),
      ),
      6.autoGap,
      Rxb(() {
        final selected = _selectedZone.value;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            borderRadius: 14.autoCircular,
            dropdownColor: white,
            icon: Svg('chevron_down', size: 16.sf, color: AppTheme.ash),
            style: TS.w500.size(13.sf).col(AppTheme.forestGreen),
            items: OutageService.zones.map((z) {
              final label = z.name == currentZone
                  ? '${z.name} (Ma position)'
                  : z.name;
              return DropdownMenuItem<String>(
                value: z.name,
                child: label.styledText(
                  TS.w500.size(13.sf).col(AppTheme.forestGreen),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) _selectedZone.set(value);
            },
          ),
        )
            .withPadding(horizontal: 14.sx, vertical: 2.sy)
            .container(
              color: AppTheme.surfaceTint,
              borderRadius: 12.autoCircular,
              border: Border.all(color: AppTheme.line),
            );
      }),
      16.autoGap,
      Text.rich(
        TextSpan(
          style: TS.w500.size(12.sf).col(AppTheme.slate),
          children: [
            const TextSpan(text: 'Précision rapide '),
            TextSpan(
              text: '(optionnel)',
              style: TS.w400.size(12.sf).col(AppTheme.ash),
            ),
          ],
        ),
      ),
      6.autoGap,
      TextField(
        controller: _noteController,
        maxLength: 70,
        style: TS.w400.size(13.sf).col(AppTheme.forestGreen),
        decoration: InputDecoration(
          counterText: '',
          hintText: 'Ex: Baisse de tension depuis 15 min, vers la pharmacie...',
          hintStyle: TS.w400.size(13.sf).col(AppTheme.ash),
          filled: true,
          fillColor: AppTheme.surfaceTint,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.sx,
            vertical: 12.sy,
          ),
          border: OutlineInputBorder(
            borderRadius: 12.autoCircular,
            borderSide: const BorderSide(color: AppTheme.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: 12.autoCircular,
            borderSide: const BorderSide(color: AppTheme.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: 12.autoCircular,
            borderSide: const BorderSide(color: AppTheme.forestGreen),
          ),
        ),
      ),
      18.autoGap,
      'Publier le signalement'
          .styledText(TS.w600.size(14.sf).col(AppTheme.inkBlack))
          .center()
          .withPadding(vertical: 14.sy)
          .container(
            color: AppTheme.mintGreen,
            borderRadius: 16.autoCircular,
            boxShadow: [
              BoxShadow(
                color: AppTheme.forestGreen.withValues(alpha: 0.16),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          )
          .onTap(_submit)
          .fastPressable(),
    ].column(mainAxisSize: .min, crossAxisAlignment: .stretch);
  }
}

class _TypeOptionCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? white : AppTheme.forestGreen;
    final subFg = selected ? white.withValues(alpha: 0.78) : AppTheme.slate;

    return [
          Svg(icon, size: 20.sf, color: fg),
          4.autoGap,
          title.styledText(TS.w600.size(12.sf).col(fg)),
          subtitle.styledText(TS.w400.size(10.sf).col(subFg)),
        ]
        .column(mainAxisSize: .min, crossAxisAlignment: .center)
        .withPadding(vertical: 12.sy, horizontal: 10.sx)
        .fastBox(
          color: selected ? AppTheme.forestGreen : AppTheme.surfaceTint,
          borderRadius: 12.autoCircular,
          border: Border.all(
            color: selected ? AppTheme.forestGreen : AppTheme.line,
          ),
        )
        .onTap(onTap)
        .fastPressable();
  }
}
