import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';
import '../models/reading_preferences.dart';
import '../providers/reading_preferences_provider.dart';

class DetailScreen extends StatelessWidget {
  final Article article;

  const DetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReadingPreferencesProvider>(
      builder: (context, prefsProvider, _) {
        final prefs = prefsProvider.preferences;
        
        // Màu nền theo theme
        final backgroundColor = switch (prefs.theme) {
          ReadingTheme.light => Colors.white,
          ReadingTheme.sepia => const Color(0xFFF4ECD8),
          ReadingTheme.dark => const Color(0xFF1A1A1A),
        };

        // Màu chữ theo theme
        final textColor = switch (prefs.theme) {
          ReadingTheme.light => Colors.black87,
          ReadingTheme.sepia => const Color(0xFF5B4636),
          ReadingTheme.dark => const Color(0xFFE0E0E0),
        };

        // Font family
        final fontFamily = switch (prefs.fontFamily) {
          AppFontFamily.sansSerif => 'Roboto',
          AppFontFamily.serif => 'Merriweather',
          AppFontFamily.monospace => 'RobotoMono',
        };

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            title: const Text('Chi tiết'),
            backgroundColor: backgroundColor,
            foregroundColor: textColor,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.text_fields),
                onPressed: () => _showSettingsSheet(context, prefsProvider),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ảnh header với xử lý lỗi
                if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: article.imageUrl!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 250,
                      color: backgroundColor == Colors.white 
                          ? Colors.grey[200] 
                          : Colors.grey[800],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 180,
                      color: backgroundColor == Colors.white 
                          ? Colors.grey[200] 
                          : Colors.grey[900],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported_outlined, 
                            size: 48, 
                            color: textColor.withOpacity(0.4),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Không thể tải ảnh',
                            style: TextStyle(
                              color: textColor.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tiêu đề
                      Text(
                        article.title,
                        style: TextStyle(
                          fontSize: prefs.fontSize + 8,
                          fontWeight: FontWeight.bold,
                          fontFamily: fontFamily,
                          color: textColor,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Thông tin nguồn và ngày
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: textColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.source, size: 16, color: textColor.withOpacity(0.7)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                article.sourceName,
                                style: TextStyle(
                                  color: textColor.withOpacity(0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(Icons.access_time, size: 16, color: textColor.withOpacity(0.7)),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat('dd/MM/yyyy').format(article.publishedAt),
                              style: TextStyle(color: textColor.withOpacity(0.7)),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Nội dung
                      Text(
                        article.content ?? article.description ?? 'Không có nội dung',
                        style: TextStyle(
                          fontSize: prefs.fontSize,
                          fontFamily: fontFamily,
                          color: textColor,
                          height: 1.7,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Nút đọc bài gốc
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _openArticleUrl(context),
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Đọc bài viết đầy đủ'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Mở link bài báo gốc
  Future<void> _openArticleUrl(BuildContext context) async {
    final url = Uri.parse(article.url);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không thể mở link bài viết')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  void _showSettingsSheet(BuildContext context, ReadingPreferencesProvider provider) {
    final prefs = provider.preferences;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '⚙️ Tùy chỉnh đọc',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              // Chọn màu nền
              const Text('Màu nền', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: ReadingTheme.values.map((theme) {
                  final label = switch (theme) {
                    ReadingTheme.light => 'Sáng',
                    ReadingTheme.sepia => 'Sepia',
                    ReadingTheme.dark => 'Tối',
                  };
                  final color = switch (theme) {
                    ReadingTheme.light => Colors.white,
                    ReadingTheme.sepia => const Color(0xFFF4ECD8),
                    ReadingTheme.dark => const Color(0xFF1A1A1A),
                  };
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: prefs.theme == theme,
                        onSelected: (_) => provider.setTheme(theme),
                        backgroundColor: color,
                        selectedColor: color,
                        side: BorderSide(
                          color: prefs.theme == theme 
                            ? Theme.of(context).primaryColor 
                            : Colors.grey.shade300,
                          width: prefs.theme == theme ? 2 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Cỡ chữ
              Text('Cỡ chữ: ${prefs.fontSize.toInt()}sp', 
                style: const TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: prefs.fontSize,
                min: 12,
                max: 28,
                divisions: 8,
                label: '${prefs.fontSize.toInt()}',
                onChanged: (value) => provider.setFontSize(value),
              ),

              const SizedBox(height: 16),

              // Font chữ
              const Text('Font chữ', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: AppFontFamily.values.map((font) {
                  final label = switch (font) {
                    AppFontFamily.sansSerif => 'Sans Serif',
                    AppFontFamily.serif => 'Serif',
                    AppFontFamily.monospace => 'Monospace',
                  };
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(label, style: const TextStyle(fontSize: 12)),
                        selected: prefs.fontFamily == font,
                        onSelected: (_) => provider.setFontFamily(font),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}