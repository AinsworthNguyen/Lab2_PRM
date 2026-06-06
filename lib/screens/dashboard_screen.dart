import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/journal_provider.dart';
import 'detail_screen.dart';

class ResearchDashboardScreen extends StatelessWidget {
  const ResearchDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        backgroundColor: colorScheme.primary,
      ),
      body: Consumer<JournalProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.publications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.dashboard_customize_rounded, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No Data Available',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ).animate().fade();
          }

          final topPaper = provider.topInfluentialPaper;

          return ListView(
            padding: const EdgeInsets.all(20.0),
            physics: const BouncingScrollPhysics(),
            children: [
              Text(
                'Overview',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: colorScheme.primary),
              ).animate().fadeIn().slideX(),
              const SizedBox(height: 16),

              // Key Metrics Row 1
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      context,
                      'Total Pubs',
                      provider.totalPublications.toString(),
                      Icons.library_books_rounded,
                    ).animate().fadeIn(duration: 400.ms),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildMetricCard(
                      context,
                      'Avg Citations',
                      provider.averageCitationCount.toStringAsFixed(1),
                      Icons.auto_graph_rounded,
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Top Entities Row 2
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      context,
                      'Top Author',
                      provider.topAuthor,
                      Icons.person_rounded,
                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildMetricCard(
                      context,
                      'Top Journal',
                      provider.topJournal,
                      Icons.menu_book_rounded,
                    ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Most Influential Paper Highlight
              if (topPaper != null) ...[
                Text(
                  'Most Influential Paper',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: colorScheme.primary),
                ).animate().fadeIn(delay: 400.ms).slideX(),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(publication: topPaper),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.workspace_premium_rounded, color: Colors.grey.shade700, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Top Cited',
                                  style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey.shade400),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              topPaper.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Icon(Icons.format_quote_rounded, color: Colors.grey.shade600, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${topPaper.citationCount} Citations',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricCard(
      BuildContext context, String title, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: Colors.grey.shade600),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
