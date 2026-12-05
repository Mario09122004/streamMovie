import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../controllers/movie_detail_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/review_model.dart';
import '../common/app_primary_button.dart';

class WriteReviewDialog extends StatefulWidget {
  const WriteReviewDialog({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.controller,
    this.existingReview,
  });

  final int movieId;
  final String movieTitle;
  final MovieDetailController controller;
  final ReviewModel? existingReview;

  static Future<bool> show(
    BuildContext context, {
    required int movieId,
    required String movieTitle,
    required MovieDetailController controller,
    ReviewModel? existingReview,
  }) async {
    controller.clearReviewError();
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => WriteReviewDialog(
        movieId: movieId,
        movieTitle: movieTitle,
        controller: controller,
        existingReview: existingReview,
      ),
    );
    return res ?? false;
  }

  @override
  State<WriteReviewDialog> createState() => _WriteReviewDialogState();
}

class _WriteReviewDialogState extends State<WriteReviewDialog> {
  final _commentCtrl = TextEditingController();
  int _rating = 5;

  static const _ratingLabels = <int, String>{
    1: '1 - No me gustó',
    2: '2 - Regular',
    3: '3 - Buena',
    4: '4 - Muy buena',
    5: '5 - Obra maestra',
  };

  bool get _isEditing => widget.existingReview != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReview;
    if (existing != null) {
      _rating = existing.rating;
      _commentCtrl.text = existing.comment;
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.controller.isSubmittingReview) return;
    FocusScope.of(context).unfocus();
    final ok = await widget.controller.submitReview(
      widget.movieId,
      _rating,
      _commentCtrl.text,
      editingReviewId: widget.existingReview?.id,
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final err = widget.controller.reviewErrorMessage;
        final isSubmitting = widget.controller.isSubmittingReview;

        return PointerInterceptor(
          child: Dialog(
            backgroundColor: AppColors.darkSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isEditing ? 'Editar mi reseña' : 'Escribe tu reseña',
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                widget.movieTitle,
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: isSubmitting ? null : () => Navigator.of(context).pop(false),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final star = i + 1;
                        return IconButton(
                          iconSize: 32,
                          onPressed: isSubmitting ? null : () => setState(() => _rating = star),
                          icon: Icon(
                            star <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                            color: AppColors.star,
                          ),
                        );
                      }),
                    ),
                    Text(
                      _ratingLabels[_rating] ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.star),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _commentCtrl,
                      minLines: 4,
                      maxLines: 5,
                      maxLength: 500,
                      enabled: !isSubmitting,
                      decoration: const InputDecoration(
                        hintText: '¿Qué te pareció la historia, actuaciones o efectos?',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (err != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, size: 18, color: AppColors.error),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                err,
                                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppPrimaryButton(
                      label: _isEditing ? 'Guardar cambios' : 'Publicar reseña',
                      isLoading: isSubmitting,
                      onPressed: isSubmitting ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
