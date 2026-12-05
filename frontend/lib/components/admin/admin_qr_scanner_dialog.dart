import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../controllers/admin_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../common/app_primary_button.dart';
import 'ticket_validation_result_card.dart';

class AdminQrScannerDialog extends StatefulWidget {
  const AdminQrScannerDialog({super.key, required this.controller});

  final AdminController controller;

  static Future<void> show(BuildContext context, AdminController controller) {
    controller.resetValidationState();
    return showDialog<void>(
      context: context,
      builder: (_) => AdminQrScannerDialog(controller: controller),
    );
  }

  @override
  State<AdminQrScannerDialog> createState() => _AdminQrScannerDialogState();
}

class _AdminQrScannerDialogState extends State<AdminQrScannerDialog>
    with SingleTickerProviderStateMixin {
  final _codeCtrl = TextEditingController();
  final _scannerCtrl = MobileScannerController();
  late final AnimationController _laserAnim;

  @override
  void initState() {
    super.initState();
    _laserAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserAnim.dispose();
    _scannerCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final ctrl = widget.controller;
    if (ctrl.isValidatingTicket || ctrl.lastValidationResult != null || ctrl.validationError != null) {
      return;
    }
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        _codeCtrl.text = ctrl.extractTicketCode(raw);
        ctrl.validateTicketCode(raw);
        break;
      }
    }
  }

  void _scanNext() {
    _codeCtrl.clear();
    widget.controller.resetValidationState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final hasResult = ctrl.lastValidationResult != null || ctrl.validationError != null;

        return PointerInterceptor(
          child: Dialog(
            backgroundColor: AppColors.darkSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary, size: 22),
                            const SizedBox(width: AppSpacing.sm),
                            Text('Escanear / Validar QR', style: theme.textTheme.titleLarge),
                          ],
                        ),
                        IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close, size: 18)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: SizedBox(
                        width: 220,
                        height: 220,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              MobileScanner(
                                controller: _scannerCtrl,
                                onDetect: _onDetect,
                                errorBuilder: (_, _) => _CameraUnavailableBox(theme: theme),
                              ),
                              _AnimatedScanOverlay(animation: _laserAnim),
                              Positioned(
                                top: AppSpacing.xs,
                                right: AppSpacing.xs,
                                child: IconButton.filledTonal(
                                  iconSize: 16,
                                  tooltip: 'Cambiar cámara',
                                  onPressed: _scannerCtrl.switchCamera,
                                  icon: const Icon(Icons.cameraswitch_outlined),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _codeCtrl,
                            textCapitalization: TextCapitalization.characters,
                            onSubmitted: (_) => ctrl.validateTicketCode(_codeCtrl.text),
                            decoration: const InputDecoration(
                              hintText: 'Ej. MOV-522458',
                              labelText: 'Código manual o lector USB',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AppPrimaryButton(
                          label: 'Verificar Boleto',
                          isLoading: ctrl.isValidatingTicket,
                          onPressed: () => ctrl.validateTicketCode(_codeCtrl.text),
                        ),
                      ],
                    ),
                    if (hasResult) ...[
                      const SizedBox(height: AppSpacing.lg),
                      TicketValidationResultCard(
                        result: ctrl.lastValidationResult,
                        errorMessage: ctrl.validationError,
                        onScanNext: _scanNext,
                      ),
                    ],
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

class _CameraUnavailableBox extends StatelessWidget {
  const _CameraUnavailableBox({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.darkSurfaceElevated,
      padding: const EdgeInsets.all(AppSpacing.md),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.videocam_off_outlined, size: 32, color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.xs),
          Text('Cámara no disponible', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text('Usa entrada manual o lector USB abajo.', style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _AnimatedScanOverlay extends StatelessWidget {
  const _AnimatedScanOverlay({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.7), width: 2),
        ),
        child: AnimatedBuilder(
          animation: animation,
          builder: (_, _) => Align(
            alignment: Alignment(0, -0.8 + (animation.value * 1.6)),
            child: Container(height: 2, margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md), color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

