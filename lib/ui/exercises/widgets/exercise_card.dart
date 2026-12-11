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
            colors: [colors.surfaceElevated, colors.surfaceSunken],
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
