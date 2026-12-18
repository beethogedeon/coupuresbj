import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/services/outage_service.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/widgets/app_bottom_sheet.dart';

class ReportBottomSheet extends StatefulWidget {
  final OutageType initialType;
  final String? initialNote;

  const ReportBottomSheet({
    super.key,
    this.initialType = OutageType.electricite,
    this.initialNote,
  });

  static Future<void> show(
    BuildContext context, {
    OutageType initialType = OutageType.electricite,
    String? initialNote,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: 'Signaler une coupure',
      subtitle: 'Informez vos voisins en temps réel',
      child: ReportBottomSheet(
        initialType: initialType,
        initialNote: initialNote,
      ),
    );
  }

  @override
  State<ReportBottomSheet> createState() => _ReportBottomSheetState();
}

class _ReportBottomSheetState extends State<ReportBottomSheet> {
  late final _selectedType = widget.initialType.rx;
  late final _selectedZone = OutageStore.instance.currentZone.value.rx;
  late final _noteController = TextEditingController(
    text: widget.initialNote ?? '',
  );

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
        TS.w600.size(12.sf).col(AppTheme.slate),
      ),
      10.autoGap,
      Rxb(() {
        final type = _selectedType.value;
        return [
          _TypeOption(
            title: 'Électricité',
            subtitle: 'SBEE',
            selected: type == OutageType.electricite,
            onTap: () => _selectedType.set(OutageType.electricite),
          ).expanded(),
          _TypeOption(
            title: 'Eau',
            subtitle: 'SONEB',
            selected: type == OutageType.eau,
            onTap: () => _selectedType.set(OutageType.eau),
          ).expanded(),
        ].row(spacing: 10.sx);
      }),
      16.autoGap,
      'Quartier / Zone précise'.styledText(
        TS.w600.size(12.sf).col(AppTheme.slate),
      ),
      8.autoGap,
      Rxb(() {
        final selected = _selectedZone.value;
        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            borderRadius: 20.autoCircular,
            dropdownColor: white,
            icon: Svg('chevron_down', size: 16.sf, color: AppTheme.ash),
            style: TS.w500.size(13.sf).col(AppTheme.inkBlack),
            items: OutageService.zones.map((z) {
              final label = z.name == currentZone
                  ? '${z.name} (Ma position)'
                  : z.name;
              return DropdownMenuItem<String>(
                value: z.name,
                child: label.styledText(
                  TS.w500.size(13.sf).col(AppTheme.inkBlack),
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
            .withPadding(horizontal: 16.sx, vertical: 3.sy)
            .container(
              color: AppTheme.neutralSurface,
              borderRadius: 18.autoCircular,
            );
      }),
      16.autoGap,
      Text.rich(
        TextSpan(
          style: TS.w600.size(12.sf).col(AppTheme.slate),
          children: [
            const TextSpan(text: 'Précision rapide '),
            TextSpan(
              text: '(optionnel)',
              style: TS.w400.size(12.sf).col(AppTheme.ash),
            ),
          ],
        ),
      ),
      8.autoGap,
      TextField(
        controller: _noteController,
        maxLength: 70,
        style: TS.w400.size(13.sf).col(AppTheme.inkBlack),
        decoration: InputDecoration(
          counterText: '',
          hintText: 'Ex: Baisse de tension vers la pharmacie...',
          hintStyle: TS.w400.size(13.sf).col(AppTheme.ash),
          filled: true,
          fillColor: AppTheme.neutralSurface,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.sx,
            vertical: 13.sy,
          ),
          border: OutlineInputBorder(
            borderRadius: 18.autoCircular,
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: 18.autoCircular,
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: 18.autoCircular,
            borderSide: const BorderSide(color: AppTheme.inkBlack, width: 1.2),
          ),
        ),
      ),
      22.autoGap,
      'Signaler une coupure'
          .styledText(TS.w700.size(15.sf).col(white))
          .center()
          .withPadding(vertical: 16.sy)
          .container(
            color: AppTheme.alertRed,
            borderRadius: 100.autoCircular,
            boxShadow: [
              BoxShadow(
                color: AppTheme.alertRed.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          )
          .onTap(_submit)
          .fastPressable(),
    ].column(mainAxisSize: .min, crossAxisAlignment: .stretch);
  }
}

class _TypeOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? white : AppTheme.inkBlack;
    final subFg = selected ? white.withValues(alpha: 0.72) : AppTheme.ash;

    return [
          title.styledText(TS.w700.size(14.sf).col(fg)),
          2.autoGap,
          subtitle.styledText(TS.w400.size(11.sf).col(subFg)),
        ]
        .column(mainAxisSize: .min, crossAxisAlignment: .center)
        .withPadding(vertical: 16.sy, horizontal: 12.sx)
        .fastBox(
          color: selected ? AppTheme.inkBlack : AppTheme.neutralSurface,
          borderRadius: 22.autoCircular,
        )
        .onTap(onTap)
        .fastPressable();
  }
}
