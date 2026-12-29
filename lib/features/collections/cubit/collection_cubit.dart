import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/features/collections/models/gourmet_collection.dart';
import 'package:flutter_gourmet_app/features/collections/repositories/collection_repository.dart';
import 'package:flutter_gourmet_app/features/users/models/demo_user.dart';
import 'package:flutter_gourmet_app/features/users/repositories/user_repository.dart';

class CollectionsState {
  const CollectionsState({
    this.user,
    this.collections = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final DemoUser? user;
  final List<GourmetCollection> collections;
  final bool isLoading;
  final String? errorMessage;

  CollectionsState copyWith({
    DemoUser? user,
    List<GourmetCollection>? collections,
    bool? isLoading,
    String? errorMessage,
  }) => CollectionsState(
    user: user ?? this.user,
    collections: collections ?? this.collections,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: errorMessage,
  );
}

class CollectionCubit extends Cubit<CollectionsState> {
  CollectionCubit(this._users, this._collections)
    : super(const CollectionsState());

  final UserRepository _users;
  final CollectionRepository _collections;
  DemoUser _activeUser = UserRepository.eda;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      await _users.ensureDemoUsers();
      await _collections.ensureMyList(_activeUser.id);
      final collections = await _collections.getForOwner(_activeUser.id);
      emit(CollectionsState(user: _activeUser, collections: collections));
    } catch (_) {
      emit(
        state.copyWith(isLoading: false, errorMessage: 'Veriler yüklenemedi.'),
      );
    }
  }

  Future<void> switchUser(DemoUser user) async {
    _activeUser = user;
    await load();
  }

  Future<bool> createCollection({
    required String name,
    String? description,
    String? inviteeId,
  }) async {
    final user = state.user;
    if (user == null || name.trim().isEmpty) return false;
    try {
      await _collections.create(
        ownerId: user.id,
        name: name.trim(),
        description: description?.trim(),
        inviteeId: inviteeId,
      );
      await load();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Koleksiyon kaydedilemedi.'));
      return false;
    }
  }

  Future<bool> updateCollection(
    GourmetCollection collection, {
    required String name,
    String? description,
  }) async {
    if (name.trim().isEmpty) return false;
    try {
      await _collections.update(
        id: collection.id,
        name: name,
        description: description,
      );
      await load();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Koleksiyon güncellenemedi.'));
      return false;
    }
  }

  Future<bool> deleteCollection(GourmetCollection collection) async {
    try {
      final user = state.user;
      if (user == null) return false;
      final deleted = await _collections.delete(collection, user.id);
      if (!deleted) {
        emit(state.copyWith(errorMessage: 'My List silinemez.'));
        return false;
      }
      await load();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Koleksiyon silinemedi.'));
      return false;
    }
  }
}
