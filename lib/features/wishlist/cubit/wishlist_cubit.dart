import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/features/wishlist/models/wishlist_item.dart';
import 'package:flutter_gourmet_app/features/wishlist/repositories/wishlist_repository.dart';

class WishlistCubit extends Cubit<List<WishlistItem>> {
  WishlistCubit(this._repository, this.userId) : super(const []);
  final WishlistRepository _repository;
  final String userId;

  Future<void> load() async => emit(await _repository.getForUser(userId));
  Future<void> add({
    required String name,
    required String city,
    required String district,
    String? note,
  }) async {
    await _repository.add(
      userId: userId,
      name: name,
      city: city,
      district: district,
      note: note,
    );
    await load();
  }

  Future<void> remove(String id) async {
    await _repository.remove(id);
    await load();
  }
}
