import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_mirror/core/constants/app_colors.dart';
import 'package:mind_mirror/core/widgets/app_card.dart';
import 'package:mind_mirror/features/scenarios/application/providers.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';
import 'package:mind_mirror/features/progress/application/progress_provider.dart';
import 'package:mind_mirror/core/utils/recommendation_engine.dart';
import 'package:mind_mirror/core/utils/insights_generator.dart';
import 'package:mind_mirror/core/providers/quote_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mind_mirror/features/progress/domain/user_progress.dart';

// State providers for search and filters
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedTagsProvider = StateProvider<Set<String>>((ref) => {});
final selectedDifficultyProvider = StateProvider<String?>((ref) => null);

// Filtered scenarios provider
final filteredScenariosProvider = Provider<AsyncValue<List<Scenario>>>((ref) {
  final scenariosAsync = ref.watch(scenariosProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final selectedTags = ref.watch(selectedTagsProvider);
  final selectedDifficulty = ref.watch(selectedDifficultyProvider);

  return scenariosAsync.whenData((scenarios) {
    return scenarios.where((scenario) {
      // Search filter
      final matchesSearch = searchQuery.isEmpty ||
          scenario.title.toLowerCase().contains(searchQuery) ||
          scenario.description.toLowerCase().contains(searchQuery);

      // Tag filter
      final matchesTags = selectedTags.isEmpty ||
          scenario.tags.any((tag) => selectedTags.contains(tag));

      // Difficulty filter
      final matchesDifficulty = selectedDifficulty == null ||
          scenario.difficulty == selectedDifficulty;

      return matchesSearch && matchesTags && matchesDifficulty;
    }).toList();
  });
});

// Get all unique tags from scenarios
final allTagsProvider = Provider<List<String>>((ref) {
  final scenariosAsync = ref.watch(scenariosProvider);
  return scenariosAsync.when(
    data: (scenarios) {
      final tags = <String>{};
      for (final scenario in scenarios) {
        tags.addAll(scenario.tags);
      }
      return tags.toList()..sort();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Recommended scenarios provider
final recommendedScenariosProvider = Provider<List<Scenario>>((ref) {
  final scenariosAsync = ref.watch(scenariosProvider);
  final progressAsync = ref.watch(userProgressProvider);
  
  return scenariosAsync.when(
    data: (scenarios) => progressAsync.when(
      data: (progress) {
        final engine = RecommendationEngine();
        return engine.getRecommendations(
          allScenarios: scenarios,
          progress: progress,
          limit: 3,
        );
      },
      loading: () => [],
      error: (_, __) => [],
    ),
    loading: () => [],
    error: (_, __) => [],
  );
});

// User insights provider
final userInsightsProvider = Provider<List<String>>((ref) {
  final progressAsync = ref.watch(userProgressProvider);
  
  return progressAsync.when(
    data: (progress) {
      final generator = InsightsGenerator();
      return generator.generateInsights(progress);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTags = ref.watch(selectedTagsProvider);
    final selectedDifficulty = ref.watch(selectedDifficultyProvider);
    final filteredScenarios = ref.watch(filteredScenariosProvider);
    final insights = ref.watch(userInsightsProvider);
    final recommendedScenarios = ref.watch(recommendedScenariosProvider);
    final progressAsync = ref.watch(userProgressProvider);
    final allTags = ref.watch(allTagsProvider);
    final dailyQuote = ref.watch(dailyQuoteProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MindMirror'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // 1. STATUS SECTION (Header)
          progressAsync.when(
            data: (progress) => _buildHeaderSection(context, progress),
            loading: () => _buildHeaderSection(context, null),
            error: (_, __) => _buildHeaderSection(context, null),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                
                // 2. UP NEXT (Featured Scenario)
                _buildSectionHeader(context, 'Up Next', Icons.play_circle_outline),
                const SizedBox(height: 12),
                _buildFeaturedScenario(context, recommendedScenarios).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                
                const SizedBox(height: 32),
                
                // 3. DISCOVER (Grid: Encyclopedia & Wisdom)
                _buildSectionHeader(context, 'Discover', Icons.explore_outlined),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDiscoverCard(
                        context: context,
                        title: 'Encyclopedia',
                        subtitle: '50+ Biases',
                        icon: Icons.menu_book_rounded,
                        color: Colors.blue,
                        onTap: () => context.push('/biases'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: dailyQuote.when(
                        data: (quote) => _buildDiscoverCard(
                          context: context,
                          title: 'Daily Wisdom',
                          subtitle: 'Tap to read',
                          icon: Icons.lightbulb_outline,
                          color: Colors.amber,
                          onTap: () => _showQuoteDialog(context, quote),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                
                const SizedBox(height: 32),
                
                // 4. LIBRARY (Search & List)
                _buildSectionHeader(context, 'Library', Icons.library_books_outlined),
                const SizedBox(height: 12),
                
                // Search & Filter Row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search scenarios...',
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                        ),
                        onChanged: (value) {
                          ref.read(searchQueryProvider.notifier).state = value;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.filter_list,
                          color: selectedTags.isNotEmpty || selectedDifficulty != null
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        onPressed: () => _showFilterBottomSheet(context),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 400.ms),
                
                const SizedBox(height: 16),
                
                // Active Filters
                if (selectedTags.isNotEmpty || selectedDifficulty != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (selectedDifficulty != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Chip(
                                label: Text('Difficulty: ${selectedDifficulty.toUpperCase()}'),
                                onDeleted: () => ref.read(selectedDifficultyProvider.notifier).state = null,
                                backgroundColor: AppColors.primary.withOpacity(0.1),
                                labelStyle: TextStyle(color: AppColors.primary, fontSize: 12),
                                deleteIconColor: AppColors.primary,
                              ),
                            ),
                          ...selectedTags.map((tag) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Chip(
                              label: Text(tag),
                              onDeleted: () {
                                final newTags = Set<String>.from(selectedTags);
                                newTags.remove(tag);
                                ref.read(selectedTagsProvider.notifier).state = newTags;
                              },
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              labelStyle: TextStyle(color: AppColors.primary, fontSize: 12),
                              deleteIconColor: AppColors.primary,
                            ),
                          )),
                          TextButton(
                            onPressed: () {
                              ref.read(selectedTagsProvider.notifier).state = {};
                              ref.read(selectedDifficultyProvider.notifier).state = null;
                            },
                            child: const Text('Clear All'),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Scenarios List
                filteredScenarios.when(
                  data: (scenarios) {
                    if (scenarios.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: AppColors.textTertiary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No scenarios found',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try adjusting your filters',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    
                    return Column(
                      children: scenarios.asMap().entries.map((entry) {
                        final index = entry.key;
                        final scenario = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AppCard(
                            onTap: () => context.push('/scenario/${scenario.id}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        scenario.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium,
                                      ),
                                    ),
                                    if (scenario.difficulty != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          scenario.difficulty!.toUpperCase(),
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  scenario.description,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                if (scenario.tags.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    children: scenario.tags.take(3).map((tag) {
                                      return Chip(
                                        label: Text(tag),
                                        backgroundColor: AppColors.background,
                                        labelStyle: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                        padding: EdgeInsets.zero,
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            ),
                          ).animate().fadeIn(delay: (500 + (index * 50)).ms).slideX(),
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Text('Error: $error'),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedScenario(BuildContext context, List<Scenario> recommended) {
    if (recommended.isEmpty) return const SizedBox.shrink();
    final scenario = recommended.first;

    return GestureDetector(
      onTap: () => context.push('/scenario/${scenario.id}'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'RECOMMENDED FOR YOU',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              scenario.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              scenario.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.play_circle_fill, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Start Scenario',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoverCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuoteDialog(BuildContext context, dynamic quote) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.amber),
            SizedBox(width: 8),
            Text('Daily Wisdom'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              quote.content,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '— ${quote.author}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, dynamic progress) {
    // Use UserProgress helper methods for quadratic level scaling
    final xp = progress?.xp ?? 0;
    final level = progress?.level ?? 1;
    final streak = progress?.currentStreak ?? 0;
    
    final currentLevelXp = UserProgress.getXpForLevel(level);
    final nextLevelXp = UserProgress.getXpForLevel(level + 1);
    final xpInCurrentLevel = xp - currentLevelXp;
    final xpNeededForNextLevel = nextLevelXp - currentLevelXp;
    final progressValue = UserProgress.getLevelProgress(xp);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            Theme.of(context).scaffoldBackgroundColor,
          ],
          stops: const [0.0, 0.8],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting and Streak
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ready to challenge your mind?',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (streak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 4),
                      Text(
                        '$streak Day Streak',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ).animate().scale(delay: 200.ms, curve: Curves.elasticOut),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Enhanced Level Progress
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.stars_rounded, color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Level $level',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Master of Logic', // Placeholder title
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$xpInCurrentLevel / $xpNeededForNextLevel XP',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${xpNeededForNextLevel - xpInCurrentLevel} XP to next level',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final selectedTags = ref.watch(selectedTagsProvider);
          final selectedDifficulty = ref.watch(selectedDifficultyProvider);
          final allTags = ref.watch(allTagsProvider);

          return Container(
            padding: const EdgeInsets.all(24),
            height: MediaQuery.of(context).size.height * 0.7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filters',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(selectedTagsProvider.notifier).state = {};
                        ref.read(selectedDifficultyProvider.notifier).state = null;
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Difficulty',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildFilterOption(
                      context,
                      'Easy',
                      selectedDifficulty == 'easy',
                      () => ref.read(selectedDifficultyProvider.notifier).state = 
                          selectedDifficulty == 'easy' ? null : 'easy',
                    ),
                    const SizedBox(width: 8),
                    _buildFilterOption(
                      context,
                      'Medium',
                      selectedDifficulty == 'medium',
                      () => ref.read(selectedDifficultyProvider.notifier).state = 
                          selectedDifficulty == 'medium' ? null : 'medium',
                    ),
                    const SizedBox(width: 8),
                    _buildFilterOption(
                      context,
                      'Hard',
                      selectedDifficulty == 'hard',
                      () => ref.read(selectedDifficultyProvider.notifier).state = 
                          selectedDifficulty == 'hard' ? null : 'hard',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Topics',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: allTags.map((tag) {
                        final isSelected = selectedTags.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: isSelected,
                          onSelected: (selected) {
                            final newTags = Set<String>.from(selectedTags);
                            if (selected) {
                              newTags.add(tag);
                            } else {
                              newTags.remove(tag);
                            }
                            ref.read(selectedTagsProvider.notifier).state = newTags;
                          },
                          selectedColor: AppColors.primary.withValues(alpha: 0.2),
                          checkmarkColor: AppColors.primary,
                          backgroundColor: Theme.of(context).cardColor,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterOption(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }
}
