import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class BeerLevelCard extends ConsumerStatefulWidget {
  final ScaleData scale;

  const BeerLevelCard({super.key, required this.scale});

  @override
  ConsumerState<BeerLevelCard> createState() => _BeerLevelCardState();
}

class _BeerLevelCardState extends ConsumerState<BeerLevelCard>
    with SingleTickerProviderStateMixin {
  static const List<int> _kegSizes = [0, 10, 15, 20, 30, 50];
  bool _isLoading = false;
  late AnimationController _progressAnimationController;
  late Animation<double> _progressAnimation;
  double _previousProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(
        parent: _progressAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _progressAnimationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(BeerLevelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final kegCapacity = widget.scale.activeKeg * 2;
    final newProgress = kegCapacity > 0
        ? (widget.scale.beersLeft / kegCapacity).clamp(0.0, 1.0)
        : 0.0;

    if (newProgress != _previousProgress) {
      _progressAnimation = Tween<double>(
        begin: _previousProgress,
        end: newProgress,
      ).animate(
        CurvedAnimation(
          parent: _progressAnimationController,
          curve: Curves.easeOutCubic,
        ),
      );
      _progressAnimationController.forward(from: 0);
      _previousProgress = newProgress;
    }
  }

  Future<void> _setActiveKeg(int keg) async {
    setState(() => _isLoading = true);
    try {
      await ref.read(dashboardProvider.notifier).setActiveKeg(keg: keg);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.setActiveKegFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showKegPicker() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                l10n.selectKegSize,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const Divider(height: 1),
            ..._kegSizes.map((size) {
              final isSelected = size == widget.scale.activeKeg;
              return ListTile(
                title: Text(size == 0 ? l10n.noKeg : l10n.kegLabel(size)),
                trailing: isSelected
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: _isLoading ? null : () => _setActiveKeg(size),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isValidated;
    final kegCapacity = widget.scale.activeKeg * 2;
    final progress = kegCapacity > 0
        ? (widget.scale.beersLeft / kegCapacity).clamp(0.0, 1.0)
        : 0.0;
    final isLow = widget.scale.isLow;

    // Amber/orange colors for beer theme
    const normalColor = AppColors.primaryLight;
    const lowColor = AppColors.errorLight;
    final accentColor = isLow ? lowColor : normalColor;

    // Initialize progress animation on first build
    if (_previousProgress == 0.0 && progress > 0) {
      _previousProgress = progress;
      _progressAnimation = Tween<double>(begin: 0, end: progress).animate(
        CurvedAnimation(
          parent: _progressAnimationController,
          curve: Curves.easeOutCubic,
        ),
      );
      _progressAnimationController.forward();
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: isLow
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    lowColor.withValues(alpha: 0.12),
                    lowColor.withValues(alpha: 0.04),
                  ],
                ),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '🍻',
                    style: TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      '${widget.scale.beersLeft}',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isLow)
                        const Text(
                          '⚠️',
                          style: TextStyle(fontSize: 16),
                        ),
                      Text(
                        l10n.beersLeft(widget.scale.beersLeft),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  return AnimatedBuilder(
                    animation: _progressAnimation,
                    builder: (context, child) {
                      final animatedProgress = _progressAnimation.value;
                      return Container(
                        height: 24,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            children: [
                              Container(
                                width: constraints.maxWidth * animatedProgress,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isLow
                                        ? [
                                            AppColors.errorDark,
                                            AppColors.errorLight,
                                          ]
                                        : [
                                            AppColors.primaryDark,
                                            AppColors.primaryLight,
                                          ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentColor.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                              Center(
                                child: Text(
                                  '${widget.scale.beersLeft}/$kegCapacity',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: isAuthenticated && !_isLoading ? _showKegPicker : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isLoading)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accentColor,
                            ),
                          ),
                        ),
                      Text(
                        l10n.kegLabel(widget.scale.activeKeg),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: accentColor,
                        ),
                      ),
                      if (isAuthenticated && !_isLoading) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.edit,
                          size: 20,
                          color: accentColor,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
