import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:latlong2/latlong.dart';
import '../data/order_model.dart';
import '../data/order_manager.dart';

class AdminExportPdfScreen extends StatefulWidget {
  final Color brandColor;
  final List<OrderModel>? orders;

  const AdminExportPdfScreen({
    super.key,
    this.brandColor = const Color(0xFFFF5622),
    this.orders,
  });

  @override
  State<AdminExportPdfScreen> createState() {
    return _AdminExportPdfScreenState();
  }
}

class _AdminExportPdfScreenState extends State<AdminExportPdfScreen> {
  int _selectedTimeframeIndex = 0;
  int _selectedReportTypeIndex = 0;
  bool _isGenerating = false;

  List<String> get _timeframes {
    return [
      'Current Batch (${_effectiveOrders.length} Orders)',
      'Today',
      'This Week',
      'This Month',
    ];
  }

  final List<String> _reportTypes = [
    'Executive Financial Summary',
    'Detailed Order Log',
    'Revenue & Commission Statement',
  ];

  List<OrderModel> get _effectiveOrders {
    if (widget.orders != null && widget.orders!.isNotEmpty) {
      return widget.orders!;
    }
    final managerOrders = OrderManager().orders;
    if (managerOrders.isNotEmpty) {
      return managerOrders.map((o) {
        return OrderModel(
          id: o.id,
          storeName: o.title,
          storeLogo: '',
          dishName: o.subtitle,
          customerName: o.customerName,
          customerPhone: '09171234567',
          address: o.location,
          riderName: o.riderName,
          riderAvatar: o.riderPhoto,
          price: o.totalAmount,
          time: '${o.timestamp.hour}:${o.timestamp.minute.toString().padLeft(2, '0')}',
          status: o.status,
          cityName: 'Malolos',
          centerLatLng: const LatLng(14.8560, 120.8190),
          storeLatLng: const LatLng(14.8527, 120.8160),
          riderLatLng: const LatLng(14.8565, 120.8164),
          customerLatLng: const LatLng(14.8581, 120.8242),
          routePoints: const [],
        );
      }).toList();
    }
    return [];
  }

  double get _totalGrossRevenue {
    double sum = 0;
    for (var order in _effectiveOrders) {
      final double val = double.tryParse(order.price.replaceAll('₱', '').replaceAll(',', '').trim()) ?? 0.0;
      sum += val;
    }
    return sum;
  }

  double get _platformCommission {
    return _totalGrossRevenue * 0.15;
  }

  double get _deliveryFleetCut {
    return _totalGrossRevenue * 0.10;
  }

  double get _netMerchantPayout {
    return _totalGrossRevenue - _platformCommission - _deliveryFleetCut;
  }

  Future<void> _generateAndPrintPdf() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final pdf = pw.Document();
      final reportTitle = _reportTypes[_selectedReportTypeIndex];
      final timeframe = _timeframes[_selectedTimeframeIndex];

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) {
            return [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'GOCRAVE ENTERPRISE',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        reportTitle,
                        style: pw.TextStyle(
                          fontSize: 14,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Period: $timeframe',
                        style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
                      ),
                      pw.Text(
                        'Generated: ${DateTime.now().toString().substring(0, 16)}',
                        style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(thickness: 1.5),
              pw.SizedBox(height: 20),

              pw.Container(
                padding: const EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildPdfSummaryMetric('Gross Revenue', '₱${_totalGrossRevenue.toStringAsFixed(2)}'),
                    _buildPdfSummaryMetric('Platform Cut (15%)', '₱${_platformCommission.toStringAsFixed(2)}'),
                    _buildPdfSummaryMetric('Net Payout', '₱${_netMerchantPayout.toStringAsFixed(2)}'),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                'Transaction Log (${_effectiveOrders.length} Orders)',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),

              if (_effectiveOrders.isEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 20),
                  child: pw.Center(
                    child: pw.Text(
                      'No transaction records found for this timeframe.',
                      style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                    ),
                  ),
                )
              else
                pw.Table.fromTextArray(
                  headers: ['Order ID', 'Store Name', 'Customer', 'Status', 'Amount'],
                  data: _effectiveOrders.map((o) {
                    return [o.id, o.storeName, o.customerName, o.status, o.price];
                  }).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5))),
                  cellAlignments: {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.centerLeft,
                    2: pw.Alignment.centerLeft,
                    3: pw.Alignment.center,
                    4: pw.Alignment.centerRight,
                  },
                ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async {
          return pdf.save();
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  pw.Widget _buildPdfSummaryMetric(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Export Reports & PDF Studio',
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
                    'Select Report Type',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_reportTypes.length, (index) {
                    final isSel = _selectedReportTypeIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedReportTypeIndex = index;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSel
                                ? widget.brandColor.withOpacity(0.1)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel
                                  ? widget.brandColor
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            _reportTypes[index],
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSel
                                  ? widget.brandColor
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Text(
                    'Select Timeframe',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_timeframes.length, (index) {
                    final isSel = _selectedTimeframeIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedTimeframeIndex = index;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSel
                                ? widget.brandColor.withOpacity(0.1)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel
                                  ? widget.brandColor
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            _timeframes[index],
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSel
                                  ? widget.brandColor
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateAndPrintPdf,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                      label: Text(
                        _isGenerating ? 'Generating PDF Report...' : 'Generate & Export PDF Report',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.brandColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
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
