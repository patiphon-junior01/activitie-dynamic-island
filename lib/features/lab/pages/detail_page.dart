import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controller/lab_controller.dart';
import '../model/lab_status.dart';
import '../services/sound_service.dart';

class DetailPage extends ConsumerStatefulWidget {
  const DetailPage({super.key, required this.step});

  final int step;

  @override
  ConsumerState<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends ConsumerState<DetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(SoundService.instance.stop());
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(labControllerProvider.notifier);
    final currentMission = ref.watch(labControllerProvider);
    final status = controller.detailStatusForStep(widget.step);
    final isActiveMission =
        currentMission != null && !currentMission.isCompleted;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFF0B0F1A),
              Color(0xFF10182A),
              Color(0xFF160F2E),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Text(
                status.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                status.description,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              _InfoGrid(status: status),
              const SizedBox(height: 20),
              _ProgressSection(status: status),
              const SizedBox(height: 20),
              _RobotMovementIndicator(status: status),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: SoundService.instance.stop,
                  icon: const Icon(Icons.volume_off_rounded),
                  label: const Text('🔇 Silence Alarm'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Color(0xFF3D4C74)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (isActiveMission)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: controller.resetMission,
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('❌ Cancel Mission'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF6B7A),
                      side: const BorderSide(color: Color(0xFFFF6B7A)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: controller.deployNewMission,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('🔁 Deploy New Mission'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00E5FF),
                      foregroundColor: const Color(0xFF04131A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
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
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.status});

  final LabStatus status;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        _InfoCell(label: 'From Floor', value: 'F${status.floorFrom}'),
        _InfoCell(label: 'To Floor', value: 'F${status.floorTo}'),
        _InfoCell(label: 'ETA', value: status.etaLabel),
        _InfoCell(label: 'Battery', value: '${status.batteryPercent}%'),
        _InfoCell(label: 'Progress', value: '${status.progressPercent}%'),
      ],
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.sizeOf(context).width - 60) / 2,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xAA151E34),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x5532476A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.white60),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.status});

  final LabStatus status;

  @override
  Widget build(BuildContext context) {
    final batteryColor = Color.lerp(
      const Color(0xFFFF4D6D),
      const Color(0xFF31F28D),
      status.batteryLevel.clamp(0.0, 1.0),
    )!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xAA111A2D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x55324B72)),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x3300E5FF), blurRadius: 22, spreadRadius: 2),
        ],
      ),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 180,
            width: 180,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: status.progress),
              duration: const Duration(milliseconds: 700),
              builder: (BuildContext context, double value, Widget? child) {
                return Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox(
                      height: 170,
                      width: 170,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 14,
                        backgroundColor: const Color(0xFF1F2A4A),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF00E5FF),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.smart_toy_rounded,
                          size: 48,
                          color: Color(0xFF9B5CFF),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${(value * 100).round()}%',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Battery Level',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            child: LinearProgressIndicator(
              value: status.batteryLevel,
              minHeight: 10,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: const Color(0xFF1F2A4A),
              valueColor: AlwaysStoppedAnimation<Color>(batteryColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _RobotMovementIndicator extends StatelessWidget {
  const _RobotMovementIndicator({required this.status});

  final LabStatus status;

  @override
  Widget build(BuildContext context) {
    final routeUp = isAscendingRoute(status.floorFrom, status.floorTo);
    final routeIcon = routeUp ? Icons.arrow_upward : Icons.arrow_downward;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xAA121C32),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x5532476A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            status.isNavigating
                ? 'Moving from Floor ${status.floorFrom} -> Floor ${status.floorTo}'
                : 'Robot movement monitor',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: status.progress),
            duration: const Duration(milliseconds: 700),
            builder: (BuildContext context, double value, Widget? child) {
              return Row(
                children: <Widget>[
                  Text(
                    'F${status.floorFrom}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: <Widget>[
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF213050),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        Align(
                          alignment: Alignment(-1 + (value * 2), 0),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00E5FF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Icon(
                              routeIcon,
                              size: 14,
                              color: const Color(0xFF031319),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'F${status.floorTo}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
