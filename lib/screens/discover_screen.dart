import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/discover_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/discover_deck_card.dart';
import '../widgets/error_view.dart';

/// Lists all decks from the Trivia API.
/// Shows 3 states: Loading spinner -> Success list -> Error with Retry.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Discover decks',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            // context.read: we only CALL a method here, we don't need rebuilds.
            onChanged: context.read<DiscoverProvider>().onSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Search decks...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Expanded(child: _DiscoverBody()),
      ],
    );
  }
}

class _DiscoverBody extends StatelessWidget {
  const _DiscoverBody();

  @override
  Widget build(BuildContext context) {
    // context.watch: rebuild whenever DiscoverProvider calls notifyListeners().
    final discover = context.watch<DiscoverProvider>();
    final library = context.watch<LibraryProvider>();

    switch (discover.state) {
      case LoadState.loading:
        return const Center(child: CircularProgressIndicator());

      case LoadState.error:
        return ErrorView(
          message: discover.errorMessage,
          onRetry: () => context.read<DiscoverProvider>().loadDecks(),
        );

      case LoadState.success:
        final decks = discover.visibleDecks;
        return RefreshIndicator(
          // Pull down to reload the list from the API.
          onRefresh: () => context.read<DiscoverProvider>().loadDecks(),
          child: decks.isEmpty
              ? ListView(
                  // ListView (not Center) so pull-to-refresh still works.
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Text('No decks match "${discover.searchQuery}"'),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: decks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final deckInfo = decks[index];
                    return DiscoverDeckCard(
                      deckInfo: deckInfo,
                      isInLibrary: library.hasDeck(deckInfo.id),
                    );
                  },
                ),
        );
    }
  }
}
