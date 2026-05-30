import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:openess/l10n/app_localizations.dart';
import '../../models/request.dart';
import '../../services/request_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/request_card.dart';
import 'request_detail_screen.dart';
import 'create_request_screen.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final requestService = RequestService();

    return Scaffold(
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.allRequests),
                  selected: _filter == 'all',
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l10n.popularRequests),
                  selected: _filter == 'popular',
                  onSelected: (_) => setState(() => _filter = 'popular'),
                ),
                const SizedBox(width: 8),
                if (authProvider.isAuthenticated)
                  ChoiceChip(
                    label: Text(l10n.myRequests),
                    selected: _filter == 'my',
                    onSelected: (_) => setState(() => _filter = 'my'),
                  ),
              ],
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchRequests,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Requests list
          Expanded(
            child: StreamBuilder<List<Request>>(
              stream: _getRequestStream(requestService, authProvider),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(l10n.error),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => setState(() {}),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }

                final requests = snapshot.data ?? [];

                if (requests.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(l10n.noPeopleRequests,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(l10n.noPeopleRequestsDesc,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return RequestCard(
                      request: request,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestDetailScreen(request: request),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: authProvider.isAuthenticated
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateRequestScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.createRequest),
            )
          : null,
    );
  }

  Stream<List<Request>> _getRequestStream(
      RequestService service, AuthProvider authProvider) {
    switch (_filter) {
      case 'popular':
        return service.getPopularRequests();
      case 'my':
        if (authProvider.isAuthenticated) {
          return service.getRequestsByUser(authProvider.user!.uid);
        }
        return service.getRequests();
      default:
        return service.getRequests();
    }
  }
}


