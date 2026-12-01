import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/rider_analytics_manager.dart';

class RiderAnalyticsScreen extends StatefulWidget {
  final Color brandColor;

  const RiderAnalyticsScreen({
    super.key,
    this.brandColor = const Color(0xFFFF5622),
  });

  @override
  State<RiderAnalyticsScreen> createState() {
    return _AdminRiderAnalyticsScreenState();
  }
}

class _AdminRiderAnalyticsScreenState extends State<RiderAnalyticsScreen> {
  final RiderAnalyticsManager _manager = RiderAnalyticsManager();

  @override
  void initState() {
    super.initState();
    _manager.addListener(_updateState);
  }

  @override
  void dispose() {
    _manager.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) {
      setState(() {
        
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final earnings = _manager.weeklyEarnings;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
            size: 18,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Rider Earnings & Performance Analytics',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Earnings Trend',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Track daily delivery earnings and tips collected over the past 7 days.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _RiderEarningsPainter(
                        dataPoints: earnings,
                        lineColor: widget.brandColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiderEarningsPainter extends CustomPainter {
  final List<double> dataPoints;
  final Color lineColor;

  _RiderEarningsPainter({
    required this.dataPoints,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPadding = 36.0;
    const double bottomPadding = 24.0;
    final double chartWidth = size.width - leftPadding;
    final double chartHeight = size.height - bottomPadding;

    final Paint gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final List<int> yLabels = [1500, 1000, 500, 0];
    for (int i = 0; i < yLabels.length; i++) {
      final double yPos = (i / (yLabels.length - 1)) * chartHeight;
      canvas.drawLine(
        Offset(leftPadding, yPos),
        Offset(size.width, yPos),
        gridPaint,
      );

      textPainter.text = TextSpan(
        text: '₱${yLabels[i]}',
        style: GoogleFonts.poppins(
          fontSize: 9,
          color: const Color(0xFF94A3B8),
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(0, yPos - textPainter.height / 2),
      );
    }

    if (dataPoints.isEmpty) {
      return;
    }

    final List<Offset> points = [];
    final double stepX = chartWidth / (dataPoints.length - 1);
    const double maxVal = 1500.0;

    for (int i = 0; i < dataPoints.length; i++) {
      final double x = leftPadding + (i * stepX);
      final double normalizedY = (dataPoints[i] / maxVal).clamp(0.0, 1.0);
      final double y = chartHeight - (normalizedY * chartHeight);
      points.add(Offset(x, y));
    }

    final Path linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final Offset p0 = points[i];
      final Offset p1 = points[i + 1];
      final Offset cp1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final Offset cp2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      linePath.cubicTo(
        cp1.dx,
        cp1.dy,
        cp2.dx,
        cp2.dy,
        p1.dx,
        p1.dy,
      );
    }

    final Path fillPath = Path.from(linePath);
    fillPath.lineTo(points.last.dx, chartHeight);
    fillPath.lineTo(points.first.dx, chartHeight);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.28),
          lineColor.withOpacity(0.0),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, chartHeight),
      );

    canvas.drawPath(fillPath, fillPaint);

    final Paint strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    final Paint dotOutline = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Paint dotInner = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    for (final Offset point in points) {
      canvas.drawCircle(point, 5.0, dotOutline);
      canvas.drawCircle(point, 3.5, dotInner);
    }
  }

  @override
  bool shouldRepaint(covariant _RiderEarningsPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints ||
        oldDelegate.lineColor != lineColor;
  }
}
