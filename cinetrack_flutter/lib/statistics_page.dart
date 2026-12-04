import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'services/statistics_service.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  double? moyenne;
  Map<String, int> repartition = {
    'vu': 0,
    'encours': 0,
    'avoir': 0,
  };

  bool loading = true;
  String? error;

  final Color background = const Color(0xFF10121B);
  final Color cardColor = const Color(0xFF252839);

  final List<Color> chartColors = [
    const Color(0xFF8B7CFF),
    const Color(0xFF36D6B0),
    const Color(0xFFFFB45C),
  ];

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        StatisticsService.getMoyenne(),
        StatisticsService.getRepartition(),
      ]);

      if (!mounted) return;

      setState(() {
        moyenne = results[0] as double;
        repartition = parseRepartition(results[1] as String);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Map<String, int> parseRepartition(String raw) {
    final result = {
      'vu': 0,
      'encours': 0,
      'avoir': 0,
    };

    for (final line in raw.split(RegExp(r'[\n,;]'))) {
      final parts = line.split(RegExp(r'[:=]'));
      if (parts.length < 2) continue;

      final key = parts[0]
          .toLowerCase()
          .trim()
          .replaceAll(RegExp(r'[\s_-]'), '');

      final count = int.tryParse(
        parts[1].trim().replaceAll(RegExp(r'[^0-9]'), ''),
      ) ?? 0;

      if (key == 'vu' || key == 'vus') {
        result['vu'] = count;
      } else if (key == 'encours' || key == 'encour') {
        result['encours'] = count;
      } else if (key == 'avoir' || key == 'todo' || key == 'toview') {
        result['avoir'] = count;
      }
    }

    return result;
  }

  int get total =>
      repartition.values.fold(0, (sum, value) => sum + value);

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget statisticCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget chartCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: child,
    );
  }

  Widget buildLegend(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDonutChart() {
    final values = [
      repartition['vu'] ?? 0,
      repartition['encours'] ?? 0,
      repartition['avoir'] ?? 0,
    ];

    final sections = <PieChartSectionData>[];

    for (int i = 0; i < values.length; i++) {
      if (values[i] > 0) {
        sections.add(
          PieChartSectionData(
            value: values[i].toDouble(),
            color: chartColors[i],
            radius: 22,
            showTitle: false,
          ),
        );
      }
    }

    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: sections.isEmpty
                  ? [
                      PieChartSectionData(
                        value: 1,
                        color: Colors.white12,
                        radius: 22,
                        showTitle: false,
                      ),
                    ]
                  : sections,
              centerSpaceRadius: 57,
              sectionsSpace: 4,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Films & séries',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildBarChart() {
    final values = [
      repartition['vu'] ?? 0,
      repartition['encours'] ?? 0,
      repartition['avoir'] ?? 0,
    ];

    final maxValue = values.reduce((a, b) => a > b ? a : b).toDouble();
    final chartMax = maxValue < 1 ? 5.0 : maxValue + 2;

    return SizedBox(
      height: 210,
      child: BarChart(
        BarChartData(
          maxY: chartMax,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: chartMax / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.white.withValues(alpha: 0.07),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  const labels = ['Vu', 'En cours', 'À voir'];
                  final index = value.toInt();

                  if (index < 0 || index >= labels.length) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      labels[index],
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(3, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: values[index].toDouble(),
                  color: chartColors[index],
                  width: 25,
                  borderRadius: BorderRadius.circular(7),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Text(
          'Mes statistiques',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadStatistics,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B7CFF),
              ),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                          size: 45,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: loadStatistics,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadStatistics,
                  color: const Color(0xFF8B7CFF),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                    children: [
                      const Text(
                        'Ton univers cinéma 🎬',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Découvre ton activité et tes habitudes.',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 22),

                      Row(
                        children: [
                          statisticCard(
                            'Total',
                            '$total',
                            Icons.movie_creation_outlined,
                            const Color(0xFF8B7CFF),
                          ),
                          const SizedBox(width: 12),
                          statisticCard(
                            'Note moyenne',
                            moyenne == null
                                ? '--'
                                : '${moyenne!.toStringAsFixed(1)}/10',
                            Icons.star_rounded,
                            const Color(0xFFFFC15A),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      sectionTitle(
                        'Répartition de ma collection',
                        'Visualisation par statut',
                      ),
                      const SizedBox(height: 14),

                      chartCard(
                        child: Column(
                          children: [
                            buildDonutChart(),
                            const SizedBox(height: 12),
                            buildLegend(
                              'Déjà vus',
                              repartition['vu'] ?? 0,
                              chartColors[0],
                            ),
                            buildLegend(
                              'En cours',
                              repartition['encours'] ?? 0,
                              chartColors[1],
                            ),
                            buildLegend(
                              'À voir',
                              repartition['avoir'] ?? 0,
                              chartColors[2],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      sectionTitle(
                        'Comparaison des statuts',
                        'Nombre de films et séries par catégorie',
                      ),
                      const SizedBox(height: 14),

                      chartCard(
                        child: buildBarChart(),
                      ),

                      const SizedBox(height: 22),

                      if (total > 0)
                        Container(
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF39315F),
                                Color(0xFF252839),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                color: Color(0xFFFFC15A),
                                size: 28,
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Text(
                                  'Bravo ! Tu as déjà ajouté $total films et séries à ta collection. Continue à explorer !',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        chartCard(
                          child: const Text(
                            'Ta collection est encore vide. Ajoute ton premier film ou série pour commencer tes statistiques !',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              height: 1.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
