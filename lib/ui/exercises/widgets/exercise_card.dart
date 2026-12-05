import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/exercise.dart';
import '../../theme/app_colors.dart';

/// Shared tag so the feed image flies into the detail hero.
String exerciseHeroTag(int exerciseId) => 'exercise-$exerciseId';

/// Exercise artwork with a warm placeholder that matches the palette.
class ExerciseImage extends StatelessWidget {
  const ExerciseImage({
    super.key,
    required this.name,
    this.imageUrl,
    this.fit = BoxFit.cover,
  });

  final String name;
  final String? imageUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return _Placeholder(name: name);
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, url) => _Placeholder(name: name),
      errorWidget: (context, url, error) => _Placeholder(name: name),
      imageBuilder: (context, provider) {
        return Image(image: provider, fit: fit, semanticLabel: name);
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.accentHover.withValues(alpha: 0.55),
              colors.surfaceSunken,
            ],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.sports_gymnastics,
            size: 42,
            color: colors.textPrimary.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}

/// Large card used for the first exercise in the feed.
class FeaturedExerciseCard extends StatelessWidget {
  const FeaturedExerciseCard({
    super.key,
    required this.exercise,
    required this.onTap,
    required this.onFavourite,
  });

  final Exercise exercise;
  final VoidCallback onTap;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Semantics(
      button: true,
      label: 'Open ${exercise.name}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: colors.surface,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 300,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: exerciseHeroTag(exercise.id),
                    child: ExerciseImage(
                      name: exercise.name,
                      imageUrl: exercise.imageUrl,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colors.canvas.withValues(alpha: 0.05),
                          colors.canvas.withValues(alpha: 0.55),
                          colors.canvas.withValues(alpha: 0.96),
                        ],
                        stops: const [0, 0.45, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _LevelPill(label: exercise.category),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _FavouriteButton(
                      isFavourite: exercise.isFavourite,
                      onPressed: onFavourite,
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          exercise.name,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          exercise.muscles.isEmpty
                              ? 'Calisthenics'
                              : exercise.muscles.take(3).join(' · '),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact two-column card for the feed grid.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.onTap,
    required this.onFavourite,
  });

  final Exercise exercise;
  final VoidCallback onTap;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Semantics(
      button: true,
      label: 'Open ${exercise.name}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: exerciseHeroTag(exercise.id),
                      child: ExerciseImage(
                        name: exercise.name,
                        imageUrl: exercise.imageUrl,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _LevelPill(label: exercise.category),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: _FavouriteButton(
                        isFavourite: exercise.isFavourite,
                        onPressed: onFavourite,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exercise.muscles.isEmpty
                          ? exercise.category
                          : exercise.muscles.take(2).join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceSunken.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.accentText,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _FavouriteButton extends StatelessWidget {
  const _FavouriteButton({
    required this.isFavourite,
    required this.onPressed,
    this.compact = false,
  });

  final bool isFavourite;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = compact ? 32.0 : 38.0;

    return IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      onPressed: onPressed,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.surfaceSunken.withValues(alpha: 0.82),
          shape: BoxShape.circle,
        ),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: isFavourite ? 1.12 : 1,
          child: Icon(
            isFavourite ? Icons.favorite : Icons.favorite_border,
            size: compact ? 18 : 20,
            color: isFavourite ? colors.accentText : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
