import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/pages/log_detail_page.dart';
import 'package:flutter_gourmet_app/features/logs/cubit/log_cubit.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:flutter_gourmet_app/features/notifications/cubit/invitation_cubit.dart';
import 'package:flutter_gourmet_app/features/notifications/models/review_invitation.dart';
import 'package:flutter_gourmet_app/features/notifications/repositories/invitation_repository.dart';
import 'package:material_ui/material_ui.dart';

class InvitationsPage extends StatelessWidget {
  const InvitationsPage({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        InvitationCubit(InvitationRepository(GourmetDatabase.instance), userId)
          ..load(),
    child: const _InvitationsView(),
  );
}

class _InvitationsView extends StatelessWidget {
  const _InvitationsView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Davetler')),
    body: BlocBuilder<InvitationCubit, List<ReviewInvitation>>(
      builder: (context, invitations) {
        if (invitations.isEmpty) {
          return const Center(child: Text('Bekleyen davet yok.'));
        }
        return ListView(
          children: [
            for (final invitation in invitations)
              ListTile(
                leading: const Icon(Icons.group_outlined),
                title: Text(invitation.collectionName),
                subtitle: Text(
                  invitation.visitId == null
                      ? '${invitation.senderName} seni davet etti'
                      : '${invitation.senderName}, ${invitation.placeName} ziyaretini logladı. Sen de puanla.',
                ),
                onTap: invitation.visitId == null
                    ? null
                    : () => _openVisit(context, invitation),
                trailing: invitation.visitId != null
                    ? const Icon(Icons.chevron_right)
                    : Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Reddet',
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                _respond(context, invitation, false),
                          ),
                          IconButton(
                            tooltip: 'Kabul et',
                            icon: const Icon(Icons.check),
                            onPressed: () =>
                                _respond(context, invitation, true),
                          ),
                        ],
                      ),
              ),
          ],
        );
      },
    ),
  );

  Future<void> _respond(
    BuildContext context,
    ReviewInvitation invitation,
    bool accepted,
  ) async {
    if (accepted) {
      await context.read<InvitationCubit>().accept(invitation);
    } else {
      await context.read<InvitationCubit>().decline(invitation);
    }
    if (!context.mounted) return;
    await context.read<CollectionCubit>().load();
  }

  Future<void> _openVisit(
    BuildContext context,
    ReviewInvitation invitation,
  ) async {
    final invitations = context.read<InvitationCubit>();
    final collections = context.read<CollectionCubit>();
    final repository = LogRepository(GourmetDatabase.instance);
    try {
      final logs = await repository.getForCollection(
        collectionId: invitation.collectionId,
        userId: invitations.userId,
      );
      final matches = logs.where((log) => log.visitId == invitation.visitId);
      if (!context.mounted) return;
      if (matches.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ziyaret bulunamadı veya erişiminiz yok.'),
          ),
        );
        return;
      }
      await invitations.markSeen(invitation);
      await collections.load();
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => LogCubit(
              repository,
              userId: invitations.userId,
              collectionId: invitation.collectionId,
            )..load(),
            child: LogDetailPage(
              log: matches.first,
              userId: invitations.userId,
              collectionId: invitation.collectionId,
              isCollaborative: true,
            ),
          ),
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Ziyaret açılamadı.')));
      }
    }
  }
}
