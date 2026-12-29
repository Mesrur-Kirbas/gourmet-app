import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/collections/models/gourmet_collection.dart';
import 'package:flutter_gourmet_app/features/collections/pages/new_group_page.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/pages/collection_detail_page.dart';
import 'package:flutter_gourmet_app/features/notifications/pages/invitations_page.dart';
import 'package:flutter_gourmet_app/features/notifications/repositories/invitation_repository.dart';
import 'package:flutter_gourmet_app/features/search/pages/search_page.dart';
import 'package:flutter_gourmet_app/features/wishlist/pages/wishlist_page.dart';
import 'package:material_ui/material_ui.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gourmet'),
        centerTitle: true,
        actions: [
          BlocBuilder<CollectionCubit, CollectionsState>(
            builder: (context, state) => FutureBuilder<int>(
              future: InvitationRepository(GourmetDatabase.instance)
                  .pendingCount(state.user?.id ?? ''),
              builder: (context, snapshot) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      final user = context.read<CollectionCubit>().state.user;
                      if (user != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SearchPage(userId: user.id),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.search),
                    tooltip: 'Ara',
                  ),
                  IconButton(
                    onPressed: () {
                      final user = context.read<CollectionCubit>().state.user;
                      if (user != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => WishlistPage(userId: user.id),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.bookmark_outline),
                    tooltip: 'Denenecek mekanlar',
                  ),
                  IconButton(
                    onPressed: () {
                      final user = context.read<CollectionCubit>().state.user;
                      if (user != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: context.read<CollectionCubit>(),
                              child: InvitationsPage(userId: user.id),
                            ),
                          ),
                        );
                      }
                    },
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_outlined),
                        if ((snapshot.data ?? 0) > 0)
                          Positioned(
                            right: -7,
                            top: -7,
                            child: CircleAvatar(
                              radius: 9,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .error,
                              child: Text(
                                '${snapshot.data}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    tooltip: 'Davetler',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: BlocConsumer<CollectionCubit, CollectionsState>(
        listener: (context, state) {
          if (state.errorMessage case final error?) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error)));
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.collections.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: context.read<CollectionCubit>().load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Text(
                  state.user == null
                      ? 'Günlüğün'
                      : '${state.user!.displayName}’in günlüğü',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Mekânlarını ve deneyimlerini koleksiyonlarında tut.',
                ),
                const SizedBox(height: 20),
                if (state.collections.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: Center(child: Text('Henüz koleksiyon yok.')),
                  ),
                ...state.collections.map(
                  (item) => _CollectionCard(
                    collection: item,
                    onTap: state.user == null
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: context.read<CollectionCubit>(),
                                child: CollectionDetailPage(
                                  collection: item,
                                  userId: state.user!.id,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewCollection(context),
        tooltip: 'Koleksiyon oluştur',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openNewCollection(BuildContext context) async {
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const NewGroupPage()));
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Koleksiyon eklendi.')));
    }
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, this.onTap});
  final GourmetCollection collection;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        backgroundColor: Color(collection.color),
        foregroundColor: Colors.white,
        child: Icon(
          collection.isDefaultList
              ? Icons.restaurant_menu
              : Icons.bookmark_outline,
        ),
      ),
      title: Text(collection.name),
      subtitle: Text(collection.description ?? 'Henüz deneyim eklenmedi'),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}
