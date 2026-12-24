import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Live Worker Tracking Screen
class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen>
    with TickerProviderStateMixin {
  late final AnimationController _radar = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _radar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final acceptedJob =
        s.acceptedJobs.isNotEmpty ? s.acceptedJobs.first : null;

    final workerName = (acceptedJob?.workerName ?? '').trim();
    final location = (acceptedJob?.location ?? '').trim();

    final hasWorker = workerName.isNotEmpty;

    final displayName =
        hasWorker ? workerName : 'Waiting for worker';

    final displayLocation =
        location.isNotEmpty ? location : 'Location not available';

    final fallback =
        s.isHousehold ? Routes.householdHome : Routes.workerHome;

    final initials = hasWorker
        ? workerName
            .split(' ')
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join()
        : '?';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF07111F),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(
                context,
                fallback,
                hasWorker,
                displayName,
              ),
              Expanded(
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: _MapBackground(),
                    ),

                    const Positioned(
                      top: 30,
                      left: 22,
                      child: _MapLabel(
                        icon: FontAwesomeIcons.locationDot,
                        text: 'YOUR JOB AREA',
                      ),
                    ),

                    Positioned(
                      top: 85,
                      right: 25,
                      child: _MapPlaceLabel(
                        title: displayLocation,
                        subtitle: 'Job destination',
                      ),
                    ),

                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RoutePainter(),
                      ),
                    ),

                    const Positioned(
                      top: 175,
                      right: 58,
                      child: _DestinationMarker(),
                    ),

                    Positioned(
                      left: 65,
                      bottom: 145,
                      child: _WorkerMapMarker(
                        controller: _radar,
                        name: displayName,
                        hasWorker: hasWorker,
                      ),
                    ),

                    Positioned(
                      right: 16,
                      bottom: 24,
                      child: Column(
                        children: [
                          _MapControlButton(
                            icon: FontAwesomeIcons.plus,
                            onTap: () {
                              showToast(
                                context,
                                'Map zoom is not connected yet.',
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _MapControlButton(
                            icon: FontAwesomeIcons.locationCrosshairs,
                            onTap: () {
                              showToast(
                                context,
                                'Live GPS is not connected yet.',
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    Positioned(
                      left: 16,
                      bottom: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xE6101D2D),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF26374B),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.map_outlined,
                              color: Color(0xFF34D399),
                              size: 16,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Map preview',
                              style: appText(
                                10,
                                color: Colors.white70,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _buildWorkerPanel(
                context: context,
                workerName: displayName,
                initials: initials,
                location: displayLocation,
                hasWorker: hasWorker,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String fallback,
    bool hasWorker,
    String workerName,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1929),
        border: Border(
          bottom: BorderSide(color: Color(0xFF1E3045)),
        ),
      ),
      child: Row(
        children: [
          BackBtn(
            onTap: () => Nav.back(context, fallback),
            dark: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Worker Tracking',
                  style: appText(
                    16,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hasWorker
                      ? '$workerName is assigned to your job'
                      : 'Waiting for worker assignment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(
                    10,
                    color: const Color(0xFF9CAFC3),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: hasWorker
                  ? const Color(0xFF123A31)
                  : const Color(0xFF332B1B),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: hasWorker
                    ? const Color(0xFF176B50)
                    : const Color(0xFF715323),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: hasWorker
                        ? const Color(0xFF34D399)
                        : const Color(0xFFFBBF24),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  hasWorker ? 'ASSIGNED' : 'PENDING',
                  style: appText(
                    9,
                    weight: FontWeight.w800,
                    color: hasWorker
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFFFCD34D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerPanel({
    required BuildContext context,
    required String workerName,
    required String initials,
    required String location,
    required bool hasWorker,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        19,
        20,
        20 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1929),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
        border: Border(
          top: BorderSide(color: Color(0xFF26374B)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF35465A),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 55,
                height: 55,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF10B981),
                      Color(0xFF047857),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: hasWorker
                    ? Text(
                        initials,
                        style: appText(
                          19,
                          weight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline,
                        color: Colors.white,
                        size: 27,
                      ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appText(
                        15,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          hasWorker
                              ? Icons.verified_rounded
                              : Icons.hourglass_top_rounded,
                          color: hasWorker
                              ? const Color(0xFF34D399)
                              : const Color(0xFFFBBF24),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          hasWorker
                              ? 'Assigned worker'
                              : 'No worker assigned yet',
                          style: appText(
                            10,
                            color: const Color(0xFF9CAFC3),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF14283A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      size: 16,
                      color: Color(0xFF34D399),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '-- km',
                      style: appText(
                        10,
                        weight: FontWeight.w700,
                        color: Colors.white,
                        mono: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFF142236),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF26374B),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF173B36),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFF34D399),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'JOB DESTINATION',
                        style: appText(
                          9,
                          weight: FontWeight.w700,
                          color: const Color(0xFF8296AB),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appText(
                          12,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: Color(0xFF8296AB),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: FontAwesomeIcons.phone,
                  label: 'Call Worker',
                  primary: true,
                  enabled: hasWorker,
                  onTap: () {
                    if (!hasWorker) {
                      showToast(
                        context,
                        'No worker has been assigned yet.',
                      );
                      return;
                    }

                    showToast(
                      context,
                      'Phone calling will be connected with worker profile.',
                    );
                  },
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _ActionButton(
                  icon: FontAwesomeIcons.solidComment,
                  label: 'Open Chat',
                  enabled: hasWorker,
                  onTap: () {
                    if (!hasWorker) {
                      showToast(
                        context,
                        'No worker has been assigned yet.',
                      );
                      return;
                    }

                    Nav.go(context, Routes.chat);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modern map background
class _MapBackground extends StatelessWidget {
  const _MapBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MapBackgroundPainter(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.2, -0.1),
            radius: 1.1,
            colors: [
              Color(0xFF172D40),
              Color(0xFF0B1727),
              Color(0xFF081321),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFF26394B)
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadCenter = Paint()
      ..color = const Color(0xFF405267)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final roads = <Path>[
      Path()
        ..moveTo(-30, size.height * 0.23)
        ..lineTo(size.width * 0.45, size.height * 0.35)
        ..lineTo(size.width + 30, size.height * 0.19),
      Path()
        ..moveTo(size.width * 0.1, -20)
        ..lineTo(size.width * 0.42, size.height * 0.48)
        ..lineTo(size.width * 0.75, size.height + 20),
      Path()
        ..moveTo(-20, size.height * 0.73)
        ..lineTo(size.width * 0.48, size.height * 0.62)
        ..lineTo(size.width + 20, size.height * 0.82),
      Path()
        ..moveTo(size.width * 0.85, -20)
        ..lineTo(size.width * 0.68, size.height * 0.48)
        ..lineTo(size.width * 0.92, size.height + 20),
    ];

    for (final path in roads) {
      canvas.drawPath(path, roadPaint);
      canvas.drawPath(path, roadCenter);
    }

    final blockPaint = Paint()
      ..color = const Color(0xFF1A3042).withValues(alpha: 0.55);

    for (int i = 0; i < 5; i++) {
      for (int j = 0; j < 4; j++) {
        final rect = Rect.fromLTWH(
          i * size.width / 4.5 + 10,
          j * size.height / 4 + 12,
          24,
          17,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(4),
          ),
          blockPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Route illustration
class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.69)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.50,
        size.width * 0.42,
        size.height * 0.72,
        size.width * 0.51,
        size.height * 0.52,
      )
      ..cubicTo(
        size.width * 0.61,
        size.height * 0.31,
        size.width * 0.72,
        size.height * 0.48,
        size.width * 0.83,
        size.height * 0.26,
      );

    final glow = Paint()
      ..color = const Color(0x5534D399)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final line = Paint()
      ..color = const Color(0xFF34D399)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, glow);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Worker map marker
class _WorkerMapMarker extends StatelessWidget {
  const _WorkerMapMarker({
    required this.controller,
    required this.name,
    required this.hasWorker,
  });

  final AnimationController controller;
  final String name;
  final bool hasWorker;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final scale = 0.85 + controller.value * 0.3;

        return SizedBox(
          width: 125,
          height: 115,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0x4434D399),
                      width: 2,
                    ),
                  ),
                ),
              ),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF059669),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x6634D399),
                      blurRadius: 22,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  hasWorker
                      ? Icons.engineering_rounded
                      : Icons.person_search_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 125),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1929),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: const Color(0xFF31516A),
                    ),
                  ),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(
                      9,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Destination marker
class _DestinationMarker extends StatelessWidget {
  const _DestinationMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFDC5757),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x665F1717),
                blurRadius: 16,
              ),
            ],
          ),
          child: const Icon(
            Icons.home_work_rounded,
            color: Colors.white,
            size: 21,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF321F2A),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'DESTINATION',
            style: appText(
              8,
              weight: FontWeight.w800,
              color: const Color(0xFFFCA5A5),
            ),
          ),
        ),
      ],
    );
  }
}

class _MapLabel extends StatelessWidget {
  const _MapLabel({
    required this.icon,
    required this.text,
  });

  // FaIcon requires FaIconData.
  final FaIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xDD102033),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF30465C),
        ),
      ),
      child: Row(
        children: [
          FaIcon(
            icon,
            size: 10,
            color: const Color(0xFF34D399),
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: appText(
              8,
              weight: FontWeight.w800,
              color: const Color(0xFFB8C9D9),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPlaceLabel extends StatelessWidget {
  const _MapPlaceLabel({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 165),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xEEFFFFFF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: Color(0xFFDC5757),
            size: 19,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appText(
                    10,
                    weight: FontWeight.w800,
                    color: const Color(0xFF172033),
                  ),
                ),
                Text(
                  subtitle,
                  style: appText(
                    8,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.onTap,
  });

  // FaIcon requires FaIconData.
  final FaIconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF142236),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF30465C),
            ),
          ),
          child: FaIcon(
            icon,
            color: Colors.white,
            size: 15,
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.enabled = true,
  });

  // FaIcon requires FaIconData.
  final FaIconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final background = primary
        ? const Color(0xFF059669)
        : const Color(0xFF192B40);

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: primary
                  ? null
                  : Border.all(
                      color: const Color(0xFF30465C),
                    ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(
                  icon,
                  size: 13,
                  color: Colors.white,
                ),
                const SizedBox(width: 9),
                Text(
                  label,
                  style: appText(
                    11,
                    weight: FontWeight.w700,
                    color: Colors.white,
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