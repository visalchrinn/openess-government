import 'package:flutter/material.dart';
import 'package:openess/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/request.dart';

class RequestCard extends StatelessWidget {
  final Request request;
  final VoidCallback onTap;

  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (request.imageUrls.isNotEmpty)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: request.imageUrls.first,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) =>
                      Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      ),
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status and Category
                  Row(
                    children: [
                      _buildStatusChip(context, request.status),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(request.category),
                        avatar: const Icon(Icons.category, size: 16),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    request.title,
                    style: theme.textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    request.description,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Support count and date
                  Row(
                    children: [
                      Icon(Icons.thumb_up_outlined,
                          size: 16, color: theme.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        '${request.supportCount} ${l10n.supports}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const Spacer(),
                      Icon(Icons.calendar_today,
                          size: 14, color: theme.textTheme.bodySmall!.color),
                      const SizedBox(width: 4),
                      Text(
                        timeago.format(request.createdAt),
                        style: theme.textTheme.bodySmall,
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

  Widget _buildStatusChip(BuildContext context, RequestStatus status) {
    final l10n = AppLocalizations.of(context)!;
    Color color;
    String label;

    switch (status) {
      case RequestStatus.pending:
        color = Colors.orange;
        label = l10n.pending;
        break;
      case RequestStatus.inProgress:
        color = Colors.blue;
        label = l10n.inProgress;
        break;
      case RequestStatus.completed:
        color = Colors.green;
        label = l10n.completed;
        break;
      case RequestStatus.rejected:
        color = Colors.red;
        label = l10n.rejected;
        break;
    }

    return Chip(
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.1),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: color),
    );
  }
}

