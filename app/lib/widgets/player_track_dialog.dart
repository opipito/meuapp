import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';

class TrackOption {
  final String id;
  final String label;
  final VoidCallback onSelect;

  const TrackOption({
    required this.id,
    required this.label,
    required this.onSelect,
  });
}

class PlayerTrackDialog extends StatefulWidget {
  final String title;
  final String selectedId;
  final List<TrackOption> options;
  final UnifiedPlayerController controller;

  const PlayerTrackDialog({
    super.key,
    required this.title,
    required this.selectedId,
    required this.options,
    required this.controller,
  });

  @override
  State<PlayerTrackDialog> createState() => _PlayerTrackDialogState();
}

class _PlayerTrackDialogState extends State<PlayerTrackDialog> {
  late final ScrollController _scroll;
  late final List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    final idx = widget.options.indexWhere((o) => o.id == widget.selectedId);
    final offset = idx > 1 ? (idx - 1) * 32.0 : 0.0;
    _scroll = ScrollController(initialScrollOffset: offset);
    _nodes = List.generate(widget.options.length, (_) => FocusNode());
    widget.controller.addListener(_onCtrlChanged);
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    _scroll.dispose();
    widget.controller.removeListener(_onCtrlChanged);
    super.dispose();
  }

  bool _closing = false;

  void _onCtrlChanged() {
    if (!widget.controller.showControls && mounted && !_closing) {
      _closing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  void _moveFocus(int delta) {
    if (_nodes.isEmpty) return;
    final cur = _nodes.indexWhere((n) => n.hasFocus);
    final base = cur >= 0 ? cur : 0;
    final next = (base + delta).clamp(0, _nodes.length - 1);
    _nodes[next].requestFocus();
    final ctx = _nodes[next].context;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.5, duration: const Duration(milliseconds: 100));
    }
  }

  Widget _buildRow(BuildContext context, TrackOption opt, int index) {
    final active = opt.id == widget.selectedId;
    final hasSelected = widget.options.any((o) => o.id == widget.selectedId);
    return _TrackRow(
      focusNode: _nodes[index],
      label: opt.label,
      active: active,
      autofocus: hasSelected ? active : index == 0,
      onTap: () {
        opt.onSelect();
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = widget.options.isEmpty
        ? Center(child: Text('Nenhuma faixa disponível.', style: AppTypography.synopsis.copyWith(fontSize: 12)))
        : SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.only(right: 8),
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.options.length; i++)
                    _buildRow(context, widget.options[i], i),
                ],
              ),
            ),
          );
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Focus(
        onKeyEvent: (_, ev) {
          if (ev is KeyDownEvent || ev is KeyRepeatEvent) {
            widget.controller.resetHideTimer();
            final k = ev.logicalKey;
            if (k == LogicalKeyboardKey.arrowUp) {
              _moveFocus(-1);
              return KeyEventResult.handled;
            }
            if (k == LogicalKeyboardKey.arrowDown) {
              _moveFocus(1);
              return KeyEventResult.handled;
            }
            if (k == LogicalKeyboardKey.arrowLeft ||
                k == LogicalKeyboardKey.arrowRight) {
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          onHover: (_) => widget.controller.resetHideTimer(),
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(onTap: () => Navigator.of(context).pop()),
              ),
              Positioned(
                right: 32,
                bottom: 134,
                child: Container(
                  width: 180,
                  height: 135,
                  padding: const EdgeInsets.fromLTRB(12, 10, 6, 8),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AppTypography.rowTitle.copyWith(
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackRow extends StatefulWidget {
  final FocusNode focusNode;
  final String label;
  final bool active;
  final bool autofocus;
  final VoidCallback onTap;

  const _TrackRow({
    required this.focusNode,
    required this.label,
    required this.active,
    required this.autofocus,
    required this.onTap,
  });

  @override
  State<_TrackRow> createState() => _TrackRowState();
}

class _TrackRowState extends State<_TrackRow> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlight);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlight);
    super.dispose();
  }

  void _onHighlight(FocusHighlightMode _) {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8);
    final showFocus = _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return InkWell(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      borderRadius: radius,
      onFocusChange: (v) => setState(() => _focused = v),
      onTap: widget.onTap,
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: showFocus ? Colors.white.withValues(alpha: 0.16) : Colors.transparent,
            borderRadius: radius,
            border: Border.all(
              color: showFocus ? Colors.white54 : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                child: widget.active
                    ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                    : null,
              ),
              Expanded(
                child: Text(
                  widget.label,
                  style: AppTypography.synopsis.copyWith(color: Colors.white, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
  }
}
