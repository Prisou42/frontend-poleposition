
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/news.dart';

class NewsRow extends StatelessWidget {
  final News news;

  const NewsRow({
    super.key,
    required this.news,
  });

  static const Color poleRed = Color(0xFFE10600);
  static const Color poleSurface = Color(0xFF171717);
  static const Color poleGrey = Color(0xFFAAAAAA);

  Future<void> _openArticle(BuildContext context) async {
    final uri = Uri.tryParse(news.link);

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lien de l’article invalide.'),
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d’ouvrir cet article.'),
          ),
        );
      }
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l’ouverture de l’article.'),
        ),
      );
    }
  }

  Widget _buildImage() {
    if (news.image == null || news.image!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Image.network(
      news.image!,
      width: double.infinity,
      height: 205,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 160,
          width: double.infinity,
          color: poleSurface,
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 42,
              color: poleGrey,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: poleSurface,
      margin: const EdgeInsets.symmetric(vertical: 9),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Color(0xFF292929),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: news.link.isEmpty
            ? null
            : () => _openArticle(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (news.image != null && news.image!.isNotEmpty)
              _buildImage(),

            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 3,
                    decoration: BoxDecoration(
                      color: poleRed,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    news.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          height: 1.35,
                        ),
                  ),

                  if (news.description != null &&
                      news.description!.isNotEmpty) ...[
                    const SizedBox(height: 9),

                    Text(
                      news.description!,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: poleGrey,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  const Divider(
                    color: Color(0xFF333333),
                    height: 1,
                  ),

                  const SizedBox(height: 13),

                  const Row(
                    children: [
                      Text(
                        'LIRE L’ARTICLE',
                        style: TextStyle(
                          color: poleRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.8,
                        ),
                      ),

                      SizedBox(width: 8),

                      Icon(
                        Icons.arrow_forward,
                        size: 16,
                        color: poleRed,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
