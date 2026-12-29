/*
 * This file is part of PiliPlus
 *
 * PiliPlus is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * PiliPlus is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with PiliPlus.  If not, see <https://www.gnu.org/licenses/>.
 */

// ignore_for_file: library_private_types_in_public_api

import 'dart:math' as math;

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/slotted_helper.dart';
import 'package:PiliPlus/pages/video/widgets/video_layout_constraints.dart';
import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/rendering.dart'
    show BoxHitTestResult, RenderObjectVisitor;
import 'package:flutter/widgets.dart';

enum _VideoType { appBar, player, body, intro }

class VideoLayout
    extends SlottedMultiChildRenderObjectWidget<_VideoType, RenderBox> {
  const VideoLayout({
    super.key,
    required this.layoutType,

    required this.appBar,
    required this.player,
    required this.body,
    required this.intro,

    required this.padding,
    required this.isPortrait,
    required this.isFullScreen,
    this.isOfficialLayout = false,
    this.isSideCollapsed = false,
    this.appBarHeight,
  });

  final VideoLayoutType layoutType;

  final Widget? appBar;
  final Widget player;
  final Widget body;
  final Widget? intro;

  final EdgeInsets padding;
  final bool isPortrait;
  final bool isFullScreen;
  final bool isOfficialLayout;
  final bool isSideCollapsed;
  final double? appBarHeight;

  @override
  Iterable<_VideoType> get slots => _VideoType.values;

  @override
  Widget? childForSlot(slot) => switch (slot) {
    .appBar => appBar,
    .player => player,
    .body => body,
    .intro => intro,
  };

  @override
  _RenderVideoLayout createRenderObject(BuildContext context) {
    return _RenderVideoLayout(
      layoutType: layoutType,
      padding: padding,
      isPortrait: isPortrait,
      isFullScreen: isFullScreen,
      isOfficialLayout: isOfficialLayout,
      isSideCollapsed: isSideCollapsed,
      appBarHeight: appBarHeight,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderVideoLayout renderObject,
  ) {
    renderObject
      ..layoutType = layoutType
      ..padding = padding
      ..isPortrait = isPortrait
      ..isFullScreen = isFullScreen
      ..isOfficialLayout = isOfficialLayout
      ..isSideCollapsed = isSideCollapsed
      ..appBarHeight = appBarHeight;
  }
}

class _RenderVideoLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<_VideoType, RenderBox> {
  RenderBox? get appBar => childForSlot(.appBar);
  RenderBox get player => childForSlot(.player)!;
  RenderBox get body => childForSlot(.body)!;
  RenderBox? get intro => childForSlot(.intro);

  _RenderVideoLayout({
    required this._layoutType,
    required this._padding,
    required this._isPortrait,
    required this._isFullScreen,
    required this._isOfficialLayout,
    required this._isSideCollapsed,
    this._appBarHeight,
  });

  VideoLayoutType _layoutType;
  set layoutType(VideoLayoutType value) {
    if (_layoutType == value) return;
    _layoutType = value;
    markNeedsLayout();
  }

  EdgeInsets _padding;
  EdgeInsets get padding => _padding;
  set padding(EdgeInsets value) {
    if (_padding == value) return;
    _padding = value;
    markNeedsLayout();
  }

  bool _isPortrait;
  bool get isPortrait => _isPortrait;
  set isPortrait(bool value) {
    if (_isPortrait == value) return;
    _isPortrait = value;
    markNeedsLayout();
  }

  bool _isFullScreen;
  bool get isFullScreen => _isFullScreen;
  set isFullScreen(bool value) {
    if (_isFullScreen == value) return;
    _isFullScreen = value;
    markNeedsLayout();
  }

  bool _isOfficialLayout;
  bool get isOfficialLayout => _isOfficialLayout;
  set isOfficialLayout(bool value) {
    if (_isOfficialLayout == value) return;
    _isOfficialLayout = value;
    markNeedsLayout();
  }

  bool _isSideCollapsed;
  bool get isSideCollapsed => _isSideCollapsed;
  set isSideCollapsed(bool value) {
    if (_isSideCollapsed == value) return;
    _isSideCollapsed = value;
    markNeedsLayout();
  }

  double? _appBarHeight;
  double? get appBarHeight => _appBarHeight;
  set appBarHeight(double? value) {
    if (_appBarHeight == value) return;
    _appBarHeight = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final constraints = this.constraints;
    final maxWidth = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;
    size = constraints.biggest;

    Size appBarSize = .zero;
    final appBar = this.appBar;
    if (appBar != null) {
      appBarSize = Size(
        maxWidth,
        isFullScreen ? 0.0 : (_appBarHeight ?? padding.top),
      );
      appBar.layout(BoxConstraints.tight(appBarSize));
      setOffset(appBar, .zero);
    }

    final availableHeight = maxHeight - appBarSize.height;

    if (isFullScreen) {
      final player = this.player
        ..layout(BoxConstraints.tight(Size(maxWidth, maxHeight)));
      setOffset(player, .zero);
      return;
    }

    if (_isOfficialLayout) {
      if (_isSideCollapsed) {
        final player = this.player
          ..layout(
            BoxConstraints.tight(
              Size(maxWidth - padding.horizontal, availableHeight),
            ),
          );
        setOffset(player, Offset(padding.left, appBarSize.height));
        return;
      }

      final rightWidth = clampDouble(maxWidth * 0.28, 360, 420);
      final playerWidth = maxWidth - rightWidth;
      final player = this.player
        ..layout(
          BoxConstraints.tight(
            Size(playerWidth - padding.left, availableHeight),
          ),
        );
      setOffset(player, Offset(padding.left, appBarSize.height));

      final body = this.body
        ..layout(
          BoxConstraints.tight(
            Size(rightWidth - padding.right, availableHeight),
          ),
        );
      setOffset(body, Offset(playerWidth, appBarSize.height));
      return;
    }

    switch (_layoutType) {
      case .V:
        throw ArgumentError();

      case .HLV:
        final playerHeight = maxHeight - appBarSize.height - padding.bottom;
        final playerWidth = playerHeight / Style.aspectRatio16x9;
        final bodyWidth = math.max(
          0.0,
          (maxWidth - playerWidth - padding.horizontal) / 2,
        );
        final player = this.player
          ..layout(BoxConstraints.tight(Size(playerWidth, playerHeight)));
        setOffset(
          player,
          Offset((maxWidth - playerWidth) / 2, appBarSize.height),
        );

        final intro = this.intro;
        final dy = appBarSize.height;
        final bodyHeight = maxHeight - dy;
        if (intro != null) {
          intro.layout(
            BoxConstraints.tight(Size(bodyWidth - padding.left, bodyHeight)),
          );
          setOffset(intro, Offset(padding.left, dy));
        }

        final body = this.body
          ..layout(
            BoxConstraints.tight(Size(bodyWidth - padding.right, bodyHeight)),
          );
        setOffset(body, Offset(maxWidth - bodyWidth - padding.right, dy));

      case .HLH:
        if (_isSideCollapsed) {
          final playerWidth = maxWidth - padding.right;
          final playerHeight = math.min(
            (playerWidth - padding.left) / Style.aspectRatio16x9,
            availableHeight * 0.72,
          );
          final player = this.player
            ..layout(
              BoxConstraints.tight(
                Size(playerWidth - padding.left, playerHeight),
              ),
            );
          setOffset(player, Offset(padding.left, appBarSize.height));

          final intro = this.intro;
          if (intro != null) {
            final dy = appBarSize.height + playerHeight;
            intro.layout(
              BoxConstraints.tight(
                Size(playerWidth - padding.left, math.max(maxHeight - dy, 0.0)),
              ),
            );
            setOffset(intro, Offset(padding.left, dy));
          }
          return;
        }

        double playerWidth =
            clampDouble(maxHeight / maxWidth * 1.08, 0.5, 0.7) * maxWidth;
        double rightWidth = maxWidth - playerWidth;
        if (maxWidth >= 720) {
          rightWidth = clampDouble(rightWidth, 360, 425);
          playerWidth = maxWidth - rightWidth;
        }
        final playerHeight = (playerWidth - padding.left) / Style.aspectRatio16x9;

        final player = this.player
          ..layout(
            BoxConstraints.tight(
              Size(playerWidth - padding.left, playerHeight),
            ),
          );
        setOffset(player, Offset(padding.left, appBarSize.height));

        final intro = this.intro;
        if (intro != null) {
          final dy = appBarSize.height + playerHeight;
          intro.layout(
            BoxConstraints.tight(
              Size(playerWidth - padding.left, math.max(maxHeight - dy, 0.0)),
            ),
          );
          setOffset(intro, Offset(padding.left, dy));
        }

        final body = this.body
          ..layout(
            BoxConstraints.tight(
              Size(rightWidth - padding.right, availableHeight),
            ),
          );
        setOffset(body, Offset(playerWidth, appBarSize.height));

      case .HS:
        final playerWidth = maxWidth;
        final playerHeight = maxHeight / 2.5;
        final bottomHeight = math.max(
          0.0,
          maxHeight - playerHeight - appBarSize.height,
        );

        final player = this.player
          ..layout(BoxConstraints.tight(Size(playerWidth, playerHeight)));
        setOffset(player, Offset(0.0, appBarSize.height));

        final bodyWidth = maxWidth - padding.horizontal;
        final dy = appBarSize.height + playerHeight;
        final body = this.body
          ..layout(BoxConstraints.tight(Size(bodyWidth, bottomHeight)));
        setOffset(
          body,
          Offset(maxWidth - bodyWidth - padding.right, dy),
        );

      case .SH || .SV:
        if (_isSideCollapsed) {
          final player = this.player
            ..layout(
              BoxConstraints.tight(
                Size(maxWidth - padding.horizontal, availableHeight),
              ),
            );
          setOffset(player, Offset(padding.left, appBarSize.height));
          return;
        }

        final playerHeight = maxHeight - padding.bottom;
        final playerWidth =
            padding.left +
            (_layoutType == .SH
                ? playerHeight * Style.aspectRatio16x9
                : playerHeight / Style.aspectRatio16x9);
        final rightWidth = maxWidth - playerWidth;
        final player = this.player
          ..layout(
            BoxConstraints.tight(
              Size(playerWidth - padding.left, playerHeight),
            ),
          );
        setOffset(player, Offset(padding.left, appBarSize.height));

        final body = this.body
          ..layout(
            BoxConstraints.tight(
              Size(rightWidth - padding.right, availableHeight),
            ),
          );
        setOffset(body, Offset(playerWidth, appBarSize.height));
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void doPaint(RenderBox? child) {
      if (child != null) {
        context.paintChild(child, getOffset(child) + offset);
      }
    }

    doPaint(player);
    if (!_isFullScreen) {
      doPaint(appBar);
      if (!_isSideCollapsed) {
        doPaint(body);
      }
      if (!_isOfficialLayout) {
        doPaint(intro);
      }
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_isFullScreen) {
      return onHitTest(player, result, position: position);
    }
    if (onHitTest(player, result, position: position)) return true;
    final appBar = this.appBar;
    if (appBar != null && onHitTest(appBar, result, position: position)) {
      return true;
    }
    if (!_isSideCollapsed && onHitTest(body, result, position: position)) {
      return true;
    }
    final intro = this.intro;
    if (!_isOfficialLayout &&
        intro != null &&
        onHitTest(intro, result, position: position)) {
      return true;
    }
    return false;
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    visitor(player);
    if (!_isFullScreen) {
      final appBar = this.appBar;
      if (appBar != null) visitor(appBar);
      if (!_isSideCollapsed) visitor(body);
      final intro = this.intro;
      if (!_isOfficialLayout && intro != null) visitor(intro);
    }
  }
}
