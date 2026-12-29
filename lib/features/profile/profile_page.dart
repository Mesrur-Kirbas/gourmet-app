import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/data_transfer/pages/data_transfer_page.dart';
import 'package:flutter_gourmet_app/features/users/repositories/user_repository.dart';
import 'package:material_ui/material_ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil')),
    body: BlocBuilder<CollectionCubit, CollectionsState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(state.user?.displayName ?? 'Demo kullanıcı'),
            subtitle: const Text('Yerel demo hesabı'),
          ),
          const Divider(),
          Text(
            'Demo kullanıcı değiştir',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ...UserRepository.demoUsers.map(
            (user) => ListTile(
              title: Text(user.displayName),
              trailing: state.user?.id == user.id
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => context.read<CollectionCubit>().switchUser(user),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.import_export),
            title: const Text('JSON aktarımı'),
            subtitle: const Text('Verini dosya veya pano ile içe/dışa aktar'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const DataTransferPage())),
          ),
        ],
      ),
    ),
  );
}
