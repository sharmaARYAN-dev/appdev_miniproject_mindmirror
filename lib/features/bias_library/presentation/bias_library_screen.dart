import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_mirror/core/constants/app_colors.dart';
import 'package:mind_mirror/core/widgets/app_card.dart';
import 'package:mind_mirror/features/scenarios/application/providers.dart';

class BiasLibraryScreen extends ConsumerStatefulWidget {
  const BiasLibraryScreen({super.key});

  @override
  ConsumerState<BiasLibraryScreen> createState() => _BiasLibraryScreenState();
}

class _BiasLibraryScreenState extends ConsumerState<BiasLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final biasesAsync = ref.watch(biasesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bias Encyclopedia'),
        actions: [
          IconButton(
            icon: const Icon(Icons.style),
            tooltip: 'Study Mode',
            onPressed: () => context.push('/flashcards'),
          ),
        ],
      ),
      body: biasesAsync.when(
        data: (biases) {
          final filteredBiases = biases.where((bias) {
            if (_searchQuery.isEmpty) return true;
            return bias.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                bias.shortDescription.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search biases...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: filteredBiases.isEmpty
                    ? Center(
                        child: Text(
                          'No biases found',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredBiases.length,
                        itemBuilder: (context, index) {
                          final bias = filteredBiases[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: AppCard(
                              onTap: () => context.push('/biases/${bias.id}'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bias.name,
                                    style: Theme.of(context).textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    bias.shortDescription,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  if (bias.tags.isNotEmpty) ...[ 
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      children: bias.tags.map((tag) {
                                        return Chip(
                                          label: Text(tag),
                                          backgroundColor: AppColors.primaryLight,
                                          labelStyle: TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 12,
                                          ),
                                          padding: EdgeInsets.zero,
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
