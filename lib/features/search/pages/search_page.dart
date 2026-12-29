import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/search/cubit/search_cubit.dart';
import 'package:flutter_gourmet_app/features/search/models/search_suggestion.dart';
import 'package:flutter_gourmet_app/features/search/repositories/search_repository.dart';
import 'package:material_ui/material_ui.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        SearchCubit(SearchRepository(GourmetDatabase.instance), userId)..load(),
    child: const _SearchView(),
  );
}

class _SearchView extends StatelessWidget {
  const _SearchView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mekân ve yemek ara')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Örn. lahmacun veya Kadıköy',
              border: OutlineInputBorder(),
            ),
            onChanged: context.read<SearchCubit>().search,
          ),
        ),
        Expanded(
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.matches.isEmpty) {
                return const Center(
                  child: Text('Eşleşen mekan veya yemek bulunamadı.'),
                );
              }
              return ListView.separated(
                itemCount: state.matches.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final suggestion = state.matches[index];
                  return ListTile(
                    leading: Icon(
                      suggestion.type == SearchSuggestionType.place
                          ? Icons.place_outlined
                          : Icons.restaurant_outlined,
                    ),
                    title: Text(suggestion.label),
                    subtitle: Text(suggestion.detail),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}
