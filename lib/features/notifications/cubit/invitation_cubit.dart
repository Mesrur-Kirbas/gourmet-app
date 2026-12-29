import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/data_structures/fifo_queue.dart';
import 'package:flutter_gourmet_app/features/notifications/models/review_invitation.dart';
import 'package:flutter_gourmet_app/features/notifications/repositories/invitation_repository.dart';

class InvitationCubit extends Cubit<List<ReviewInvitation>> {
  InvitationCubit(this._repository, this.userId) : super(const []);
  final InvitationRepository _repository;
  final String userId;
  final FifoQueue<ReviewInvitation> _queue = FifoQueue();
  Future<void> load() async {
    final invitations = await _repository.pendingFor(userId);
    while (!_queue.isEmpty) {
      _queue.dequeue();
    }
    for (final invitation in invitations) {
      _queue.enqueue(invitation);
    }
    final displayedInArrivalOrder = <ReviewInvitation>[];
    while (!_queue.isEmpty) {
      displayedInArrivalOrder.add(_queue.dequeue()!);
    }
    emit(displayedInArrivalOrder);
  }

  Future<void> accept(ReviewInvitation invitation) async {
    await _repository.accept(invitation, userId);
    await load();
  }

  Future<void> decline(ReviewInvitation invitation) async {
    await _repository.decline(invitation);
    await load();
  }

  Future<void> markSeen(ReviewInvitation invitation) async {
    await _repository.markSeen(invitation);
    await load();
  }
}
