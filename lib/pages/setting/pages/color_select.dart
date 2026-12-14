import 'dart:io' show Platform;

import 'package:PiliPlus/common/skeleton/video_card_h.dart';
import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/widgets/animated_height.dart';
import 'package:PiliPlus/common/widgets/color_palette.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/main.dart' show MyApp;
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/setting/slide_color_picker.dart';
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:collection/collection.dart';
import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class ColorSelectPage extends StatefulWidget {
  const ColorSelectPage({super.key});

  @override
  State<ColorSelectPage> createState() => _ColorSelectPageState();
}

class Item {
  Item({
    required this.expandedValue,
    required this.headerValue,
    this.isExpanded = false,
  });

  String expandedValue;
  String headerValue;
  bool isExpanded;
}

class _ColorSelectPageState extends State<ColorSelectPage> {
  final ctr = Get.put(_ColorSelectController());
  FlexSchemeVariant _dynamicSchemeVariant = Pref.schemeVariant;

  Future<void> _onChanged([bool? val]) async {
    val ??= !ctr.dynamicColor.value;
    if (val && !await MyApp.initPlatformState()) {
      SmartDialog.showToast('设备可能不支持动态取色');
      if (kReleaseMode) {
        return;
      }
    }
    ctr.dynamicColor.value = val;
    await GStorage.setting.put(SettingBoxKey.dynamicColor, val);
    Get.updateMyAppTheme();
  }

  late ThemeData theme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = theme.textTheme.titleMedium!;
    final subTitleStyle = theme.textTheme.labelMedium!.copyWith(
      color: theme.colorScheme.outline,
    );
    return SimpleScaffold(
      appBar: AppBar(title: const Text('选择应用主题')),
      body: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              ListTile(
                onTap: () async {
                  final result = await showDialog<ThemeType>(
                    context: context,
                    builder: (context) => SelectDialog<ThemeType>(
                      title: '主题模式',
                      value: ctr.themeType.value,
                      values: ThemeType.values
                          .map((e) => (e, e.label))
                          .toList(),
                    ),
                  );
                  if (result != null) {
                    try {
                      Get.find<MineController>().themeType.value = result;
                    } catch (_) {}
                    ctr.themeType.value = result;
                    GStorage.setting.put(
                      SettingBoxKey.themeMode,
                      result.index,
                    );
                    Get.changeThemeMode(
                      ThemeUtils.themeMode = result.toThemeMode,
                    );
                  }
                },
                leading: const Icon(Icons.flashlight_on_outlined),
                title: Text('主题模式', style: titleStyle),
                subtitle: Obx(
                  () => Text(
                    '当前模式：${ctr.themeType.value.label}',
                    style: subTitleStyle,
                  ),
                ),
              ),
              Obx(
                () => PopupListTile<FlexSchemeVariant>(
                  enabled: !ctr.dynamicColor.value,
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('调色板风格'),
                  value: () => (
                    _dynamicSchemeVariant,
                    _dynamicSchemeVariant.variantName,
                  ),
                  itemBuilder: (_) => FlexSchemeVariant.values
                      .map(
                        (e) => PopupMenuItem(
                          value: e,
                          child: Text(e.variantName),
                        ),
                      )
                      .toList(),
                  onSelected: (value, setState) {
                    _dynamicSchemeVariant = value;
                    GStorage.setting
                        .put(SettingBoxKey.schemeVariant, value.index)
                        .whenComplete(Get.updateMyAppTheme);
                  },
                ),
              ),
              if (!Platform.isIOS)
                Obx(
                  () => ListTile(
                    title: const Text('动态取色'),
                    leading: ExcludeFocus(
                      child: Checkbox(
                        value: ctr.dynamicColor.value,
                        onChanged: _onChanged,
                        materialTapTargetSize: .shrinkWrap,
                        visualDensity: const .new(
                          horizontal: -4,
                          vertical: -4,
                        ),
                      ),
                    ),
                    onTap: _onChanged,
                  ),
                ),
              ViewSafeArea.horizontal(
                minTop: 12,
                minLeft: 12,
                minRight: 12,
                minBottom: 12,
                child: Obx(_buildColorPanel),
              ),
              const SafeArea(top: false, child: _Preview()),
            ],
          ),
          const ViewSliverSafeArea.bottom(),
        ],
      ),
    );
  }

  Widget _buildColorPanel() {
    final currentColor = ctr.currentColor.value;
    return AnimatedHeightWidgetExt(
      expand: !ctr.dynamicColor.value,
      duration: const Duration(milliseconds: 200),
      child: Wrap(
        spacing: 22,
        runSpacing: 18,
        alignment: .center,
        children: [
          Builder(
            builder: (context) {
              final isCurr = currentColor > colorThemeTypes.length;
              final color = isCurr
                  ? Color(currentColor)
                  : colorThemeTypes[currentColor].color;
              return GestureDetector(
                behavior: .opaque,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      clipBehavior: .hardEdge,
                      contentPadding: const .symmetric(vertical: 16),
                      title: const Text('Color Picker'),
                      content: SlideColorPicker(
                        color: color,
                        onChanged: (Color? color) {
                          if (color != null) {
                            final res = color.toARGB32();
                            ctr.currentColor.value = res;
                            GStorage.setting
                                .put(SettingBoxKey.customColor, res)
                                .whenComplete(Get.updateMyAppTheme);
                          }
                        },
                      ),
                    ),
                  );
                },
                child: Column(
                  spacing: 3,
                  children: [
                    ColorPalette(
                      colorScheme: color.asColorSchemeSeed(
                        _dynamicSchemeVariant,
                        theme.brightness,
                      ),
                      selected: isCurr,
                    ),
                    Text(
                      '自定义',
                      style: TextStyle(
                        fontSize: 12,
                        color: isCurr
                            ? null
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          ...colorThemeTypes.mapIndexed(
            (i, e) {
              final color = e.color;
              final isCurr = currentColor == i;
              return GestureDetector(
                behavior: .opaque,
                onTap: () {
                  ctr.currentColor.value = i;
                  GStorage.setting
                      .put(SettingBoxKey.customColor, i)
                      .whenComplete(Get.updateMyAppTheme);
                },
                child: Column(
                  spacing: 3,
                  children: [
                    ColorPalette(
                      colorScheme: color.asColorSchemeSeed(
                        _dynamicSchemeVariant,
                        theme.brightness,
                      ),
                      selected: isCurr,
                    ),
                    Text(
                      e.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: isCurr ? null : theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ColorSelectController extends GetxController {
  final RxBool dynamicColor = Pref.dynamicColor.obs;
  final RxInt currentColor = Pref.customColor.obs;
  final Rx<ThemeType> themeType = Pref.themeType.obs;
}

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    const cardH = SizedBox(
      height: 110,
      child: VideoCardHSkeleton(skeleton: false),
    );
    const cardV = Expanded(
      child: SizedBox(
        height: 200,
        child: Card(child: VideoCardVSkeleton(skeleton: false)),
      ),
    );
    final child = Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .fromLTRB(12, 8, 8, 4),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                height: 34,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: .circle,
                    color: colorScheme.onInverseSurface,
                  ),
                  child: Center(
                    child: Text(
                      '登录',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const .all(.circular(18)),
                      color: colorScheme.onInverseSurface,
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Icon(
                          Icons.search_rounded,
                          size: 17,
                          color: colorScheme.outline,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.mail_outline_rounded, size: 21),
              ),
            ],
          ),
        ),
        DefaultTabController(
          initialIndex: 1,
          length: HomeTabType.values.length,
          child: SizedBox(
            height: 40,
            child: TabBar(
              dividerHeight: 0.5,
              dividerColor: colorScheme.outlineVariant,
              tabs: HomeTabType.values.map((e) => Tab(text: e.label)).toList(),
            ),
          ),
        ),
        ColoredBox(
          color: colorScheme.onInverseSurface,
          child: const Padding(
            padding: .symmetric(horizontal: 8, vertical: 8),
            child: Row(
              spacing: 8,
              children: [cardV, cardV],
            ),
          ),
        ),
        cardH,
        cardH,
        const SizedBox(height: 5),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(width: 0.5, color: colorScheme.outlineVariant),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: 0,
            iconSize: 22,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: NavigationBarType.values
                .map(
                  (item) => BottomNavigationBarItem(
                    icon: item.icon,
                    activeIcon: item.selectIcon,
                    label: item.label,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );

    return ExcludeFocus(
      child: IgnorePointer(
        child: Center(
          child: ConstrainedBox(
            constraints: const .new(maxWidth: 420),
            child: child,
          ),
        ),
      ),
    );
  }
}
