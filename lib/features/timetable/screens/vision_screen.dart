import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../app_router.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../../core/services/vision_service.dart';

/// Screen to capture and scan physical timetable documents using AI.
class TimetableVisionScreen extends ConsumerStatefulWidget {
  const TimetableVisionScreen({super.key});

  @override
  ConsumerState<TimetableVisionScreen> createState() => _TimetableVisionScreenState();
}

class _TimetableVisionScreenState extends ConsumerState<TimetableVisionScreen> {
  final List<XFile> _images = [];
  bool _isProcessing = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() => _images.addAll(images));
    }
  }

  Future<void> _takePhoto() async {
    final photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() => _images.add(photo));
    }
  }

  Future<void> _analyzeBatch() async {
    if (_images.isEmpty) return;

    setState(() => _isProcessing = true);
    
    try {
      // Note: In a real app, the API key should be in a secure config or env variable.
      final visionService = TimetableVisionService(apiKey: "YOUR_GEMINI_API_KEY_HERE");
      
      final List<Uint8List> bytesList = [];
      for (var img in _images) {
        bytesList.add(await img.readAsBytes());
      }
      
      final result = await visionService.parseTimetableImages(bytesList);
      
      if (mounted) {
        context.push(AppRoutes.visionReview, extra: result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI Analysis Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          GlassAppBar(
            title: 'Vision Onboarding',
            leadingIcon: Icons.auto_awesome,
            onLeadingPressed: () => context.pop(),
          ),
          
          Expanded(
            child: _images.isEmpty 
              ? _buildEmptyState(theme)
              : _buildImageGrid(theme),
          ),
          
          _buildActionPanel(theme),
        ],
      ),
    );
  }

  Widget _buildEmptyState(dynamic theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.document_scanner, size: 80, color: theme.primary.withValues(alpha: 0.2)),
          const SizedBox(height: 24),
          Text(
            'Scan Your Timetable',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: theme.onSurface),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Upload photos of all pages. AI will merge them into a single intelligent routine.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(dynamic theme) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _images.length + 1,
      itemBuilder: (ctx, idx) {
        if (idx == _images.length) {
          return _buildAddMoreCard(theme);
        }
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                color: theme.surfaceContainer,
                child: Image.network(
                   _images[idx].path, // For Flutter Web/Mobile path handling
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image)),
                ),
              ),
            ),
            Positioned(
              top: 8, right: 8,
              child: GestureDetector(
                onTap: () => setState(() => _images.removeAt(idx)),
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: theme.error,
                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAddMoreCard(dynamic theme) {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        decoration: BoxDecoration(
          color: theme.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.primary.withValues(alpha: 0.2), style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, color: theme.primary),
            const SizedBox(height: 8),
            Text('ADD PAGE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: theme.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionPanel(dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: _SmallActionBtn(
                  theme: theme, 
                  icon: Icons.camera_alt, 
                  label: 'CAMERA', 
                  onTap: _takePhoto,
                ),
              ),
              Expanded(
                child: _SmallActionBtn(
                  theme: theme, 
                  icon: Icons.photo_library, 
                  label: 'GALLERY', 
                  onTap: _pickImages,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _PrimaryActionBtn(
            theme: theme,
            label: _isProcessing ? 'SCANNING SCHEMA...' : 'REVEAL TIMETABLE',
            onTap: _analyzeBatch,
            isLoading: _isProcessing,
            enabled: _images.isNotEmpty && !_isProcessing,
          ),
        ],
      ),
    );
  }
}

class _SmallActionBtn extends StatelessWidget {
  final dynamic theme;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SmallActionBtn({required this.theme, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.outlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: theme.onSurface),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: theme.onSurface)),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActionBtn extends StatelessWidget {
  final dynamic theme;
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final bool enabled;

  const _PrimaryActionBtn({required this.theme, required this.label, required this.onTap, this.isLoading = false, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: enabled ? theme.accentGradient : null,
          color: enabled ? null : theme.outlineVariant,
          borderRadius: BorderRadius.circular(20),
          boxShadow: enabled ? [
             BoxShadow(color: theme.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))
          ] : null,
        ),
        child: Center(
          child: isLoading 
            ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: theme.onPrimary))
            : Text(label, style: TextStyle(color: theme.onPrimary, fontWeight: FontWeight.w800, letterSpacing: 2)),
        ),
      ),
    );
  }
}
