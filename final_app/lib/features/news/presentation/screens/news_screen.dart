import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/user_greeting.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../widgets/article_card.dart';
import '../../providers/news_provider.dart';

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsState = ref.watch(newsProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: const UserGreeting(color: Colors.white),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _PillSearch(
                label: 'Busca noticias',
                trailing: Icons.search_rounded,
                onTapTrailing: () {
                  ref.read(newsProvider.notifier).fetchNews(isRefresh: true);
                },
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                itemCount: newsCategories.length,
                itemBuilder: (context, index) {
                  final categoryKey = newsCategories[index];
                  final isSelected = newsState.selectedCategory == categoryKey;

                  return Padding(
                    padding: const EdgeInsets.only(right: AppSizes.sm),
                    child: FilterChip(
                      label: Text(categoryNames[categoryKey] ?? categoryKey),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          ref
                              .read(newsProvider.notifier)
                              .setCategory(categoryKey);
                        }
                      },
                      selectedColor: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: newsState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : newsState.error.isNotEmpty
                  ? EmptyState(
                      icon: Icons.error_outline,
                      title: 'Error al cargar',
                      subtitle: newsState.error,
                      actionLabel: 'Reintentar',
                      onAction: () =>
                          ref.read(newsProvider.notifier).fetchNews(),
                    )
                  : newsState.articles.isEmpty
                  ? const EmptyState(
                      icon: Icons.newspaper,
                      title: 'Sin noticias',
                      subtitle: 'No hay articulos para esta categoria.',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(newsProvider.notifier)
                          .fetchNews(isRefresh: true),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 112),
                        itemCount: newsState.articles.length,
                        itemBuilder: (context, index) {
                          return ArticleCard(
                            article: newsState.articles[index],
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillSearch extends StatelessWidget {
  final String label;
  final IconData trailing;
  final VoidCallback onTapTrailing;

  const _PillSearch({
    required this.label,
    required this.trailing,
    required this.onTapTrailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.menu_rounded,
            color: AppColors.textOnPrimary,
            size: 22,
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textOnPrimary,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            onPressed: onTapTrailing,
            icon: Icon(trailing, color: AppColors.textOnPrimary, size: 22),
          ),
        ],
      ),
    );
  }
}
