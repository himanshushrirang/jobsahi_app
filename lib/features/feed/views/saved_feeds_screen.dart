import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../models/feed_models.dart';
import '../../../shared/widgets/common/no_internet_widget.dart';

class SavedFeedsScreen extends StatefulWidget {
  const SavedFeedsScreen({super.key});

  @override
  State<SavedFeedsScreen> createState() => _SavedFeedsScreenState();
}

class _SavedFeedsScreenState extends State<SavedFeedsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(LoadSavedFeedsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Feeds'),
        centerTitle: true,
      ),
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          if (state is FeedLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is FeedError) {
            return NoInternetErrorWidget(
              errorMessage: state.message,
              onRetry: () => context.read<FeedBloc>().add(LoadSavedFeedsEvent()),
            );
          }

          if (state is FeedReady) {
            final List<FeedPost> savedFeeds = state.savedFeeds;

            if (savedFeeds.isEmpty) {
              return const Center(
                child: Text('No saved feeds found'),
              );
            }

            return ListView.builder(
              itemCount: savedFeeds.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final feed = savedFeeds[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (feed.mediaUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            feed.mediaUrl,
                            width: double.infinity,
                            height: 220,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const SizedBox.shrink(),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feed.caption.isNotEmpty
                                  ? feed.caption
                                  : 'Saved Feed',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Row(
                              children: [
                                const Icon(Icons.favorite),
                                const SizedBox(width: 4),
                                Text('${feed.likesCount}'),

                                const SizedBox(width: 16),

                                const Icon(Icons.share),
                                const SizedBox(width: 4),
                                Text('${feed.sharesCount}'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}