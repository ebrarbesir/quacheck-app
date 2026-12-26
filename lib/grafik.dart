import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/date_symbol_data_local.dart';

enum FilterType { year, month, day, none }

extension FilterTypeExtension on FilterType {
  String get label {
    switch (this) {
      case FilterType.year:
        return "Bu Yıl";
      case FilterType.month:
        return "Bu Ay";
      case FilterType.day:
        return "Bugün";
      case FilterType.none:
      default:
        return "Tümü";
    }
  }
}

class GrafikSayfasi extends StatefulWidget {
  final List<Map<String, dynamic>> veriler;
  const GrafikSayfasi({super.key, required this.veriler});

  @override
  State<GrafikSayfasi> createState() => _GrafikSayfasiState();
}

class _GrafikSayfasiState extends State<GrafikSayfasi> {
  List<_Data> tumVeriler = [];
  FilterType seciliFilter = FilterType.none;
  List<_Data> filtrelenmisVeriler = [];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('tr_TR', null).then((_) {
      _loadData();
    });
  }

  void _loadData() {
    tumVeriler = widget.veriler.map((v) {
      final tarihStr = v['tarih'] ?? "";
      final siddet = double.tryParse(v['siddet'].toString()) ?? 0.0;
      final tarih = _parseTarih(tarihStr);
      return _Data(tarih, siddet);
    }).where((d) => d.siddet <= 9).toList();

    tumVeriler.sort((a, b) => a.tarih.compareTo(b.tarih));

    print('=== VERİ YÜKLEME ===');
    print('Bugün: 5 Temmuz 2025 (${DateTime.now()})');
    print('Toplam Yüklenen Veri Sayısı: ${tumVeriler.length}');

    if (tumVeriler.isNotEmpty) {
      print('İlk Veri Tarihi: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(tumVeriler.first.tarih)}');
      print('Son Veri Tarihi: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(tumVeriler.last.tarih)}');

      // Temmuz ayındaki verileri özel kontrol
      final temmuzVerileri = tumVeriler.where((d) =>
      d.tarih.month == 7 && d.tarih.year == 2025
      ).toList();

      print('\n=== TEMMUZ AYI VERİLERİ ===');
      print('Temmuz 2025 toplam veri: ${temmuzVerileri.length}');

      for (var veri in temmuzVerileri) {
        print('  ${DateFormat('dd/MM/yyyy HH:mm:ss').format(veri.tarih)} - Şiddet: ${veri.siddet}');
      }

      // 5 Temmuz verilerini özel kontrol
      final bugunVerileri = tumVeriler.where((d) =>
      d.tarih.day == 5 && d.tarih.month == 7 && d.tarih.year == 2025
      ).toList();

      print('\n=== 5 TEMMUZ VERİLERİ ===');
      print('5 Temmuz 2025 toplam veri: ${bugunVerileri.length}');

      for (var veri in bugunVerileri) {
        print('  ${DateFormat('dd/MM/yyyy HH:mm:ss').format(veri.tarih)} - Şiddet: ${veri.siddet}');
      }
    }

    _applyFilter();
  }

  void _applyFilter() {
    setState(() {
      filtrelenmisVeriler = _filtrele(tumVeriler, seciliFilter);
      print('\n=== FİLTRELEME SONUCU ===');
      print('Filtre: ${seciliFilter.label}');
      print('Filtrelenmiş Veri: ${filtrelenmisVeriler.length}');

      if (filtrelenmisVeriler.isNotEmpty) {
        print('Filtrelenmiş İlk Veri: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(filtrelenmisVeriler.first.tarih)}');
        print('Filtrelenmiş Son Veri: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(filtrelenmisVeriler.last.tarih)}');
      }
    });
  }

  DateTime _parseTarih(String tarih) {
    try {
      List<String> formatlar = [
        "d/M/yyyy HH:mm:ss",
        "dd/MM/yyyy HH:mm:ss",
        "d/M/yyyy H:mm:ss",
        "dd/MM/yyyy H:mm:ss",
        "yyyy-MM-dd HH:mm:ss",
        "yyyy-MM-dd H:mm:ss",
        "d/M/yyyy HH:mm",
        "dd/MM/yyyy HH:mm",
        "d/M/yyyy H:mm",
        "dd/MM/yyyy H:mm"
      ];

      for (String format in formatlar) {
        try {
          final formatter = DateFormat(format);
          final parsedDate = formatter.parse(tarih);
          return parsedDate;
        } catch (e) {
          continue;
        }
      }

      throw FormatException('Desteklenmeyen tarih formatı: $tarih');
    } catch (e) {
      print('Tarih ayrıştırma hatası ("$tarih"): $e');
      return DateTime.now();
    }
  }

  List<_Data> _filtrele(List<_Data> data, FilterType filter) {
    // Bugün 5 Temmuz 2025 olarak sabit tanımla
    final bugun = DateTime(2025, 7, 5);

    print('\n=== FİLTRELEME DETAYI ===');
    print('Bugün (sabit): ${DateFormat('dd/MM/yyyy').format(bugun)}');
    print('Seçili filtre: ${filter.label}');

    switch (filter) {
      case FilterType.year:
        final filtered = data.where((d) {
          bool matches = d.tarih.year == bugun.year; // 2025
          if (matches) {
            print('Yıl eşleşmesi: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(d.tarih)} (${d.tarih.year} == ${bugun.year})');
          }
          return matches;
        }).toList();
        print('Yıl filtresi sonucu: ${filtered.length} veri');
        return filtered;

      case FilterType.month:
        final filtered = data.where((d) {
          bool matches = d.tarih.year == bugun.year && d.tarih.month == bugun.month; // 2025 ve 7
          print('Ay kontrolü: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(d.tarih)} - Yıl: ${d.tarih.year}==${bugun.year}? ${d.tarih.year == bugun.year}, Ay: ${d.tarih.month}==${bugun.month}? ${d.tarih.month == bugun.month} -> Sonuç: $matches');
          return matches;
        }).toList();
        print('Ay filtresi sonucu: ${filtered.length} veri');
        return filtered;

      case FilterType.day:
        final filtered = data.where((d) {
          bool matches = d.tarih.year == bugun.year &&
              d.tarih.month == bugun.month &&
              d.tarih.day == bugun.day; // 2025, 7, 5
          print('Gün kontrolü: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(d.tarih)} - Yıl: ${d.tarih.year}==${bugun.year}? ${d.tarih.year == bugun.year}, Ay: ${d.tarih.month}==${bugun.month}? ${d.tarih.month == bugun.month}, Gün: ${d.tarih.day}==${bugun.day}? ${d.tarih.day == bugun.day} -> Sonuç: $matches');
          return matches;
        }).toList();
        print('Bugün filtresi (${bugun.day}/${bugun.month}/${bugun.year}) sonucu: ${filtered.length} veri');
        return filtered;

      case FilterType.none:
      default:
        print('Tüm veriler gösteriliyor: ${data.length} veri');
        return List.from(data);
    }
  }

  String _formatDateByFilter(DateTime dt) {
    switch (seciliFilter) {
      case FilterType.year:
        return DateFormat('MMM', 'tr_TR').format(dt);
      case FilterType.month:
      // Bu ay filtresi için gün numarasını göster (1, 2, 3, 4, 5...)
        return DateFormat('d').format(dt);
      case FilterType.day:
        return DateFormat('HH:mm').format(dt);
      case FilterType.none:
      default:
        if (filtrelenmisVeriler.length <= 1) {
          return DateFormat('HH:mm').format(dt);
        }

        final ilkTarih = filtrelenmisVeriler.first.tarih;
        final sonTarih = filtrelenmisVeriler.last.tarih;
        final fark = sonTarih.difference(ilkTarih).inDays;

        if (fark <= 1) {
          return DateFormat('HH:mm').format(dt);
        } else if (fark <= 30) {
          return DateFormat('d MMM', 'tr_TR').format(dt);
        } else if (fark <= 365) {
          return DateFormat('MMM yy', 'tr_TR').format(dt);
        } else {
          return DateFormat('yyyy').format(dt);
        }
    }
  }

  double _calculateInterval() {
    if (filtrelenmisVeriler.length <= 1) {
      return Duration.millisecondsPerHour.toDouble();
    }

    final ilkTarih = filtrelenmisVeriler.first.tarih;
    final sonTarih = filtrelenmisVeriler.last.tarih;
    final toplamSure = sonTarih.difference(ilkTarih);

    switch (seciliFilter) {
      case FilterType.day:
        if (toplamSure.inHours <= 1) {
          return (Duration.millisecondsPerMinute * 15).toDouble();
        } else if (toplamSure.inHours <= 3) {
          return (Duration.millisecondsPerMinute * 30).toDouble();
        } else if (toplamSure.inHours <= 6) {
          return Duration.millisecondsPerHour.toDouble();
        } else if (toplamSure.inHours <= 12) {
          return (Duration.millisecondsPerHour * 2).toDouble();
        } else {
          return (Duration.millisecondsPerHour * 4).toDouble();
        }

      case FilterType.month:
      // Ay filtresi için gün bazında interval
        if (toplamSure.inDays <= 2) {
          return Duration.millisecondsPerDay.toDouble(); // 1 gün
        } else if (toplamSure.inDays <= 7) {
          return Duration.millisecondsPerDay.toDouble(); // 1 gün
        } else if (toplamSure.inDays <= 15) {
          return (Duration.millisecondsPerDay * 2).toDouble(); // 2 gün
        } else {
          return (Duration.millisecondsPerDay * 3).toDouble(); // 3 gün
        }

      case FilterType.year:
        return (Duration.millisecondsPerDay * 30).toDouble();

      case FilterType.none:
      default:
        if (toplamSure.inHours <= 24) {
          return (Duration.millisecondsPerHour * 2).toDouble();
        } else if (toplamSure.inDays <= 7) {
          return Duration.millisecondsPerDay.toDouble();
        } else if (toplamSure.inDays <= 30) {
          return (Duration.millisecondsPerDay * 3).toDouble();
        } else if (toplamSure.inDays <= 90) {
          return (Duration.millisecondsPerDay * 7).toDouble();
        } else if (toplamSure.inDays <= 365) {
          return (Duration.millisecondsPerDay * 30).toDouble();
        } else {
          return (Duration.millisecondsPerDay * 90).toDouble();
        }
    }
  }

  Widget _bottomTitleWidgets(double value, TitleMeta meta) {
    DateTime dt = DateTime.fromMillisecondsSinceEpoch(value.toInt());

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Transform.rotate(
        angle: -0.4,
        child: Text(
          _formatDateByFilter(dt),
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (filtrelenmisVeriler.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2C3E50),
          title: const Text(
            'Şiddet Zaman Grafiği',
            style: TextStyle(color: Colors.white),
          ),iconTheme: const IconThemeData(color: Colors.white),
          actionsIconTheme: const IconThemeData(color: Colors.white),
          actions: [_buildPopupMenu()],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                "Bu filtreye uygun veri bulunamadı",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _getFilterExplanation(),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  seciliFilter = FilterType.none;
                  _applyFilter();
                },
                child: const Text('Tüm Verileri Göster'),
              ),
            ],
          ),
        ),
      );
    }

    final minX = filtrelenmisVeriler.first.tarih.millisecondsSinceEpoch.toDouble();
    final maxX = filtrelenmisVeriler.last.tarih.millisecondsSinceEpoch.toDouble();
    final minY = 0.0;
    final maxY = (filtrelenmisVeriler
        .map((e) => e.siddet)
        .reduce((a, b) => a > b ? a : b) + 1).clamp(1.0, 10.0);

    final interval = _calculateInterval();

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Şiddet Zaman Grafiği',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2C3E50),
        actions: [_buildPopupMenu()],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filtre: ${seciliFilter.label}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${filtrelenmisVeriler.length} veri noktası',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
            Text(
              _getCurrentFilterInfo(),
              style: TextStyle(fontSize: 12, color: Colors.blue.shade700, fontWeight: FontWeight.w500),
            ),
            if (filtrelenmisVeriler.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Tarih Aralığı: ${DateFormat('dd.MM.yyyy HH:mm', 'tr_TR').format(filtrelenmisVeriler.first.tarih)} - ${DateFormat('dd.MM.yyyy HH:mm', 'tr_TR').format(filtrelenmisVeriler.last.tarih)}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: LineChart(
                key: ValueKey('${seciliFilter.name}_${filtrelenmisVeriler.length}'),
                LineChartData(
                  minX: minX,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: filtrelenmisVeriler
                          .map((d) => FlSpot(
                          d.tarih.millisecondsSinceEpoch.toDouble(),
                          d.siddet))
                          .toList(),
                      isCurved: true,
                      curveSmoothness: 0.2,
                      color: Colors.blue,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withOpacity(0.1),
                      ),
                      dotData: FlDotData(
                        show: filtrelenmisVeriler.length <= 50,
                        getDotPainter: (spot, percent, bar, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: Colors.blue.shade800,
                            strokeWidth: 1.5,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: interval,
                        reservedSize: 42,
                        getTitlesWidget: _bottomTitleWidgets,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: maxY > 5 ? 1 : 0.5,
                        reservedSize: 32,
                        getTitlesWidget: (value, _) => Text(
                          value % 1 == 0 ? "${value.toInt()}" : "${value.toStringAsFixed(1)}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    verticalInterval: interval,
                    horizontalInterval: maxY > 5 ? 1 : 0.5,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey.shade300,
                      strokeWidth: 1,
                    ),
                    getDrawingVerticalLine: (value) => FlLine(
                      color: Colors.grey.shade300,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.blue.shade200, width: 2),
                  ),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final date = DateTime.fromMillisecondsSinceEpoch(spot.x.toInt());
                          final formattedDate = DateFormat('dd.MM.yyyy HH:mm:ss', 'tr_TR').format(date);
                          return LineTooltipItem(
                            "$formattedDate\nŞiddet: ${spot.y.toStringAsFixed(2)}",
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCurrentFilterInfo() {
    final bugun = DateTime(2025, 7, 5); // Sabit 5 Temmuz 2025
    switch (seciliFilter) {
      case FilterType.day:
        return 'Bugün: ${DateFormat('dd MMMM yyyy', 'tr_TR').format(bugun)}';
      case FilterType.month:
        return 'Bu Ay: ${DateFormat('MMMM yyyy', 'tr_TR').format(bugun)}';
      case FilterType.year:
        return 'Bu Yıl: ${bugun.year}';
      case FilterType.none:
      default:
        return 'Tüm veriler gösteriliyor';
    }
  }

  String _getFilterExplanation() {
    final bugun = DateTime(2025, 7, 5); // Sabit 5 Temmuz 2025
    switch (seciliFilter) {
      case FilterType.day:
        return 'Bugün (${DateFormat('dd.MM.yyyy', 'tr_TR').format(bugun)}) için veri bulunamadı.\nFarklı bir gün seçin veya "Bu Ay" filtresini deneyin.';
      case FilterType.month:
        return '${DateFormat('MMMM yyyy', 'tr_TR').format(bugun)} ayı için veri bulunamadı.\n"Bu Yıl" veya "Tümü" filtresini deneyin.';
      case FilterType.year:
        return '${bugun.year} yılı için veri bulunamadı.\n"Tümü" filtresini deneyin.';
      case FilterType.none:
      default:
        return 'Hiç veri bulunamadı.\nVeri kaynağınızı kontrol edin.';
    }
  }

  PopupMenuButton<FilterType> _buildPopupMenu() {
    return PopupMenuButton<FilterType>(
      onSelected: (value) {
        seciliFilter = value;
        _applyFilter();
      },
      icon: const Icon(Icons.filter_alt_outlined),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: FilterType.none,
          child: Row(
            children: [
              Icon(
                seciliFilter == FilterType.none ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20,
                color: Colors.black,
              ),
              const SizedBox(width: 8),
              const Text("Tümü"),
            ],
          ),
        ),
        PopupMenuItem(
          value: FilterType.year,
          child: Row(
            children: [
              Icon(
                seciliFilter == FilterType.year ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20,
                color: Colors.black,
              ),
              const SizedBox(width: 8),
              const Text("Bu Yıl"),
            ],
          ),
        ),
        PopupMenuItem(
          value: FilterType.month,
          child: Row(
            children: [
              Icon(
                seciliFilter == FilterType.month ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20,
                color: Colors.black,
              ),
              const SizedBox(width: 8),
              const Text("Bu Ay"),
            ],
          ),
        ),
        PopupMenuItem(
          value: FilterType.day,
          child: Row(
            children: [
              Icon(
                seciliFilter == FilterType.day ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20,
                color: Colors.black,
              ),
              const SizedBox(width: 8),
              const Text("Bugün"),
            ],
          ),
        ),
      ],
    );
  }
}

class _Data {
  final DateTime tarih;
  final double siddet;
  _Data(this.tarih, this.siddet);
}