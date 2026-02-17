import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../controller/lab_controller.dart';
import '../model/lab_status.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  late final Animation<double> _pulseAnimation = Tween<double>(
    begin: 0.92,
    end: 1.08,
  ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(labControllerProvider);
    final controller = ref.read(labControllerProvider.notifier);
    final displayStatus = status ?? controller.lastMission;
    final isActiveMission = controller.hasActiveMission;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFF0B0F1A),
              Color(0xFF121A30),
              Color(0xFF1A1233),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Smart Building Delivery System',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Autonomous robot orchestration command center',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Center(
                  child: ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0xFF00E5FF), Color(0xFF9B5CFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x8000E5FF),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.smart_toy_rounded,
                        size: 76,
                        color: Color(0xFF0B0F1A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(child: _MissionCard(status: displayStatus)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: FilledButton.icon(
                      key: ValueKey<String>(
                        isActiveMission ? 'mission-active' : 'mission-idle',
                      ),
                      onPressed: isActiveMission
                          ? null
                          : controller.deployNewMission,
                      label: Text(
                        isActiveMission
                            ? 'Robot Mission Active'
                            : '🚀 Deploy Robot',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: const Color(0xFF031319),
                        disabledBackgroundColor: const Color(0xFF2A3352),
                        disabledForegroundColor: Colors.white70,
                        padding: const EdgeInsets.all(20),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (displayStatus != null)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.go('/detail/${displayStatus.step}');
                      },
                      icon: const Icon(Icons.dashboard_customize_rounded),
                      label: const Text('Open Command Center'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF2D3B66)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.status});

  final LabStatus? status;

  @override
  Widget build(BuildContext context) {
    final hasMission = status != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      width: double.infinity,
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: hasMission
              ? const <Color>[Color(0x6600E5FF), Color(0x669B5CFF)]
              : const <Color>[Color(0x333E4A7A), Color(0x333E4A7A)],
        ),
        boxShadow: hasMission
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x4000E5FF),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xAA111729),
              borderRadius: BorderRadius.circular(25),
            ),
            child: hasMission
                ? _ActiveMissionContent(status: status!)
                : _IdleMissionContent(
                    textStyle: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                  ),
          ),
        ),
      ),
    );
  }
}

class _IdleMissionContent extends StatelessWidget {
  const _IdleMissionContent({required this.textStyle});

  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Mission Feed',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        Text(
          'No active mission.\nDeploy a robot to initiate autonomous delivery.',
          style: textStyle,
        ),
        const Spacer(),
      ],
    );
  }
}

class _ActiveMissionContent extends StatelessWidget {
  const _ActiveMissionContent({required this.status});

  final LabStatus status;

  @override
  Widget build(BuildContext context) {
    final routeUp = isAscendingRoute(status.floorFrom, status.floorTo);
    final batteryColor = status.batteryLevel < 0.2
        ? const Color(0xFFFF5A6A)
        : const Color(0xFF00E5FF);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            status.title,
            key: ValueKey<int>(status.step),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          routeLabel(status.floorFrom, status.floorTo),
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: Row(
            key: ValueKey<String>(status.description),
            children: <Widget>[
              Icon(
                status.isNavigating
                    ? (routeUp ? Icons.arrow_upward : Icons.arrow_downward)
                    : Icons.check_circle_outline_rounded,
                color: status.isNavigating
                    ? const Color(0xFF00E5FF)
                    : Colors.greenAccent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status.description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Expanded(
              child: _MetricItem(label: 'From', value: 'F${status.floorFrom}'),
            ),
            Expanded(
              child: _MetricItem(label: 'To', value: 'F${status.floorTo}'),
            ),
            Expanded(
              child: _MetricItem(label: 'ETA', value: status.etaLabel),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Text(
              'Battery ${status.batteryPercent}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              'Progress ${status.progressPercent}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: status.batteryLevel),
          duration: const Duration(milliseconds: 700),
          builder: (BuildContext context, double value, Widget? child) {
            return LinearProgressIndicator(
              minHeight: 10,
              borderRadius: BorderRadius.circular(999),
              value: value,
              backgroundColor: const Color(0xFF1F2A4A),
              valueColor: AlwaysStoppedAnimation<Color>(batteryColor),
            );
          },
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: status.progress),
          duration: const Duration(milliseconds: 700),
          builder: (BuildContext context, double value, Widget? child) {
            return LinearProgressIndicator(
              minHeight: 10,
              borderRadius: BorderRadius.circular(999),
              value: value,
              backgroundColor: const Color(0xFF1F2A4A),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF9B5CFF),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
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
    );
  }
}
