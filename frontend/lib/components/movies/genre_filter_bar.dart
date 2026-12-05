import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/genre_model.dart';

class GenreFilterBar extends StatelessWidget {
  const GenreFilterBar({
    super.key,
    required this.genres,
    required this.selectedGenreId,
    required this.onSelectGenre,
  });

  final List<GenreModel> genres;
  final int? selectedGenreId;
  final ValueChanged<int?> onSelectGenre;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: genres.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == 0) {
            return FilterChip(
              label: const Text('Todos'),
              selected: selectedGenreId == null,
              onSelected: (_) => onSelectGenre(null),
              visualDensity: VisualDensity.compact,
            );
          }
          final genre = genres[index - 1];
          return FilterChip(
            label: Text(genre.name),
            selected: selectedGenreId == genre.id,
            onSelected: (_) => onSelectGenre(genre.id),
            visualDensity: VisualDensity.compact,
          );
        },
      ),
    );
  }
}
