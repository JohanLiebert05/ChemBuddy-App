import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/haptics.dart';
import '../../core/widgets/expressive_motion.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../data/models/reaction_models.dart';
import 'electron_flow_diagram.dart';

/// Step-through viewer for the bundled representative reaction mechanisms.
class MechanismStepViewer extends StatefulWidget {
  const MechanismStepViewer({
    super.key,
    required this.mechanism,
    this.onSwitchTo3D,
    this.initialStepIndex = 0,
    this.lessonSteps,
    this.scopeLabel,
  });

  final ReactionMechanism mechanism;
  final VoidCallback? onSwitchTo3D;
  final int initialStepIndex;
  final List<ReactionStep>? lessonSteps;
  final String? scopeLabel;

  @override
  State<MechanismStepViewer> createState() => _MechanismStepViewerState();
}

class _MechanismStepViewerState extends State<MechanismStepViewer> {
  final _transform = TransformationController();
  late List<ReactionStep> _steps;
  late Future<List<String?>> _diagrams;
  int _step = 0;
  int _replay = 0;
  bool _showFlow = true;
  double _speed = 1.0;
  Timer? _timer;
  static const _speeds = [0.5, 1.0, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(MechanismStepViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mechanism.id != widget.mechanism.id ||
        oldWidget.initialStepIndex != widget.initialStepIndex ||
        !_sameSteps(oldWidget.lessonSteps, widget.lessonSteps)) {
      _timer?.cancel();
      _timer = null;
      _step = 0;
      _transform.value = Matrix4.identity();
      _load();
    }
  }

  static bool _sameSteps(List<ReactionStep>? a, List<ReactionStep>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].stepNumber != b[i].stepNumber ||
          a[i].title != b[i].title ||
          a[i].svgAsset != b[i].svgAsset ||
          a[i].svgContent != b[i].svgContent) {
        return false;
      }
    }
    return true;
  }

  void _load() {
    _steps = widget.lessonSteps ?? widget.mechanism.steps;
    _step = widget.initialStepIndex.clamp(
      0,
      _steps.isEmpty ? 0 : _steps.length - 1,
    );
    _diagrams = Future.wait(
      _steps.map((step) async {
        if (step.svgContent case final svg? when svg.isNotEmpty) return svg;
        if (step.svgAsset == null) return null;
        try {
          return await rootBundle.loadString(step.svgAsset!);
        } on FlutterError {
          return null;
        }
      }),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _transform.dispose();
    super.dispose();
  }

  void _select(int index) {
    AppHaptics.selection();
    _timer?.cancel();
    _transform.value = Matrix4.identity();
    setState(() {
      _timer = null;
      _step = index;
    });
  }

  void _resetAll() {
    AppHaptics.selection();
    _timer?.cancel();
    _transform.value = Matrix4.identity();
    setState(() {
      _timer = null;
      _step = 0;
      _replay++;
    });
  }

  void _cycleSpeed() {
    AppHaptics.selection();
    final idx = _speeds.indexOf(_speed);
    final next = _speeds[(idx + 1) % _speeds.length];
    final wasPlaying = _timer != null;
    _timer?.cancel();
    setState(() {
      _speed = next;
      _timer = null;
    });
    if (wasPlaying) _play();
  }

  void _openFullscreen(String svg, String title) {
    AppHaptics.selection();
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${widget.mechanism.name} — $title',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close fullscreen',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: ColoredBox(
                      color: Colors.white,
                      child: InteractiveViewer(
                        minScale: 0.75,
                        maxScale: 8,
                        boundaryMargin: const EdgeInsets.all(48),
                        child: ElectronFlowDiagram(
                          svg: svg,
                          label: title,
                          showFlow: _showFlow,
                          speedMultiplier: _speed,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _play() {
    if (_timer != null) {
      _select(_step);
      return;
    }
    AppHaptics.confirm();
    _transform.value = Matrix4.identity();
    final stepMs = (4800 / _speed).round().clamp(1800, 9600);
    setState(() {
      if (_step == _steps.length - 1) _step = 0;
      _replay++;
      _timer = Timer.periodic(Duration(milliseconds: stepMs), (_) {
        if (_step == _steps.length - 1) {
          _timer?.cancel();
          setState(() => _timer = null);
          return;
        }
        _transform.value = Matrix4.identity();
        setState(() => _step++);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final current = _steps[_step];
    final hasDiagram = current.svgContent != null || current.svgAsset != null;
    final canTrace =
        current.svgAsset != null ||
        (current.svgContent?.contains('id="electron-arrows"') ?? false);
    final theme = Theme.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 280);
    return LiquidGlassContainer(
      borderRadius: 28,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.mechanism.name, style: theme.textTheme.titleLarge),
          if (widget.scopeLabel case final scopeLabel?)
            Text(scopeLabel, style: theme.textTheme.labelMedium),
          if (widget.mechanism.representativeExample case final example?) ...[
            const SizedBox(height: 6),
            Text(example, style: theme.textTheme.bodyMedium),
          ],
          if (current.svgContent?.contains('Electron source') ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Reaction-center map',
                style: theme.textTheme.labelMedium,
              ),
            ),
          const SizedBox(height: 14),
          if (hasDiagram)
            LayoutBuilder(
              builder: (context, constraints) {
                final canvasHeight = constraints.maxWidth < 520 ? 276.0 : 340.0;
                final canvasWidth = constraints.maxWidth < 520
                    ? 600.0
                    : constraints.maxWidth;
                return FutureBuilder<List<String?>>(
                  future: _diagrams,
                  builder: (context, snapshot) {
                    final svg = snapshot.hasData ? snapshot.data![_step] : null;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            height: canvasHeight,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.45),
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Stack(
                              children: [
                                if (!snapshot.hasData)
                                  const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                else if (svg == null)
                                  const Center(
                                    child: Text(
                                      'Diagram unavailable',
                                      style: TextStyle(color: Colors.black87),
                                    ),
                                  )
                                else
                                  InteractiveViewer(
                                    transformationController: _transform,
                                    minScale: 0.85,
                                    maxScale: 6.0,
                                    boundaryMargin: const EdgeInsets.all(24),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: canvasWidth,
                                        height: canvasHeight,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: AnimatedSwitcher(
                                            duration: duration,
                                            switchInCurve: Curves.easeOutCubic,
                                            switchOutCurve: Curves.easeInCubic,
                                            child: ElectronFlowDiagram(
                                              key: ValueKey((_step, _replay)),
                                              svg: svg,
                                              label: current.title,
                                              showFlow: _showFlow,
                                              speedMultiplier: _speed,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (svg != null)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Material(
                                      color: Colors.black.withValues(alpha: 0.62),
                                      borderRadius: BorderRadius.circular(10),
                                      child: IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: 'Expand fullscreen diagram',
                                        icon: const Icon(
                                          Icons.open_in_full_rounded,
                                          size: 17,
                                          color: Colors.white,
                                        ),
                                        onPressed: () =>
                                            _openFullscreen(svg, current.title),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pinch to zoom · Drag horizontally to pan · Tap expand for fullscreen textbook view',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          const SizedBox(height: 12),
          Text(
            'Step ${_step + 1} of ${_steps.length}',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: AnimatedSwitcher(
              duration: duration,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.topLeft,
                children: [...previousChildren, ?currentChild],
              ),
              child: Column(
                key: ValueKey(_step),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(current.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(current.description),
                  if (_showFlow)
                    for (final (index, flow) in current.electronFlow.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: ElectronFlowDiagram.arrowColor(index),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: flow.type == 'fishhook'
                                          ? '[1e⁻ Radical] '
                                          : '[2e⁻ Pair] ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: ElectronFlowDiagram.arrowColor(
                                          index,
                                        ),
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${flow.source} → ${flow.destination}',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: (_step + 1) / _steps.length,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SpringPress(
                child: IconButton.filledTonal(
                  tooltip: 'Previous step',
                  onPressed: _step > 0 ? () => _select(_step - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
              ),
              SpringPress(
                child: FilledButton.icon(
                  onPressed: _play,
                  icon: Icon(
                    _timer == null
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                  ),
                  label: Text(_timer == null ? 'Play steps' : 'Pause'),
                ),
              ),
              SpringPress(
                child: IconButton.filledTonal(
                  tooltip: 'Next step',
                  onPressed: _step + 1 < _steps.length
                      ? () => _select(_step + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ),
              if (canTrace)
                FilterChip(
                  label: const Text('Electron flow'),
                  selected: _showFlow,
                  onSelected: (value) => setState(() => _showFlow = value),
                ),
              if (_showFlow && canTrace)
                IconButton(
                  tooltip: 'Replay electron flow',
                  onPressed: () => setState(() => _replay++),
                  icon: const Icon(Icons.replay),
                ),
              IconButton(
                tooltip: 'Reset to step 1',
                onPressed: _resetAll,
                icon: const Icon(Icons.restart_alt_rounded),
              ),
              ActionChip(
                avatar: const Icon(Icons.speed_rounded, size: 16),
                label: Text('${_speed}x'),
                tooltip: 'Change playback speed',
                onPressed: _cycleSpeed,
              ),
              IconButton(
                tooltip: 'Reset zoom',
                onPressed: () => _transform.value = Matrix4.identity(),
                icon: const Icon(Icons.center_focus_strong),
              ),
              if (widget.onSwitchTo3D != null)
                TextButton.icon(
                  onPressed: widget.onSwitchTo3D,
                  icon: const Icon(Icons.view_in_ar_rounded),
                  label: const Text('Explore in 3D'),
                ),
            ],
          ),
          if (_showFlow && canTrace)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Full head: electron pair · fishhook: one electron. Arrows in a concerted step move together.',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
