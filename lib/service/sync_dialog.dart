import 'dart:async';
import 'package:flutter/material.dart';
import 'sync_service.dart';

class SyncDialog extends StatefulWidget {
  const SyncDialog({super.key});

  static Future<void> show(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const SyncDialog(),
    );
  }

  @override
  State<SyncDialog> createState() => _SyncDialogState();
}

class _SyncDialogState extends State<SyncDialog> {
  double _progress = 0.0;
  String _status = "جاري بدء المزامنة...";
  bool _hasError = false;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _startSync();
  }

  void _startSync() async {
    try {
      await SyncService.syncAll(
        onProgress: (progress, status) {
          if (!mounted) return;
          setState(() {
            if (progress == -1.0) {
              _hasError = true;
              _status = status;
            } else if (progress == 1.0) {
              _progress = 1.0;
              _status = status;
              _isSuccess = true;
              // إغلاق تلقائي بعد ثانية ونصف عند النجاح
              Timer(const Duration(milliseconds: 1500), () {
                if (mounted) {
                  Navigator.of(context).pop();
                }
              });
            } else {
              _progress = progress;
              _status = status;
            }
          });
        },
      
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _status = "حدث خطأ غير متوقع أثناء المزامنة";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: theme.colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // الأيقونة العلوية وحالة الحركة
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildHeaderIcon(theme),
            ),
            const SizedBox(height: 20),
            
            // العنوان
            Text(
              "مزامنة البيانات",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            
            // حالة المزامنة النصية
            Text(
              _status,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _hasError 
                    ? Colors.redAccent 
                    : _isSuccess 
                        ? Colors.green 
                        : theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            
            // شريط التقدم والنسبة
            if (!_hasError) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: _isSuccess ? 1.0 : _progress,
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _isSuccess ? Colors.green : theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${(_progress * 100).toInt()}%",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    _isSuccess ? "اكتمل" : "جاري تحميل البيانات",
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ],
            
            // زر الإغلاق عند حدوث خطأ
            if (_hasError) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 44),
                  elevation: 0,
                ),
                child: const Text(
                  "حسناً",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(ThemeData theme) {
    if (_hasError) {
      return Container(
        key: const ValueKey('error'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.error_outline_rounded,
          color: Colors.redAccent,
          size: 40,
        ),
      );
    }
    
    if (_isSuccess) {
      return Container(
        key: const ValueKey('success'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_circle_outline_rounded,
          color: Colors.green,
          size: 40,
        ),
      );
    }
    
    return Container(
      key: const ValueKey('syncing'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: 40,
        height: 40,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
        ),
      ),
    );
  }
}
