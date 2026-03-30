import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../../domain/entities/dashboard_stats.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final isAdmin = user?.isAdmin ?? false;
    final role = user?.role ?? '';

    return RefreshIndicator(
      onRefresh: () async {
        context.read<DashboardBloc>().add(DashboardRefreshRequested());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome header
            Text(
              'Bonjour, ${user?.prenom ?? ''}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              _roleLabel(role, isAdmin),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 16),

            // Search bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            ),
            const SizedBox(height: 20),

            // Stats cards
            BlocBuilder<DashboardBloc, DashboardState>(
              builder: (context, state) {
                if (state is DashboardLoading) {
                  return const SizedBox(
                    height: 100,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state is DashboardLoaded) {
                  return _StatsRow(stats: state.stats, isAdmin: isAdmin);
                }
                if (state is DashboardError) {
                  return Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(child: Text(state.message)),
                          TextButton(
                            onPressed: () => context.read<DashboardBloc>().add(DashboardLoadRequested()),
                            child: const Text('Reessayer'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 24),

            // Notifications badge
            BlocBuilder<DashboardBloc, DashboardState>(
              builder: (context, state) {
                if (state is DashboardLoaded && state.stats.unreadMessagesCount > 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Card(
                      color: Colors.blue[50],
                      child: ListTile(
                        leading: Badge(
                          label: Text('${state.stats.unreadMessagesCount}'),
                          child: const Icon(Icons.message, color: Colors.blue),
                        ),
                        title: Text(
                          '${state.stats.unreadMessagesCount} message${state.stats.unreadMessagesCount > 1 ? 's' : ''} non lu${state.stats.unreadMessagesCount > 1 ? 's' : ''}',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => context.go('/messages'),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            // Section title
            Text(
              'Acces rapide',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            // Navigation grid with role-based filtering
            _buildNavigationGrid(context, isAdmin, role),
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role, bool isAdmin) {
    if (isAdmin) return 'Administrateur';
    switch (role) {
      case 'Agent':
        return 'Agent sportif';
      case 'Sportif':
        return 'Sportif';
      case 'Collaborateur':
        return 'Collaborateur';
      default:
        return 'Plateforme de gestion de carriere sportive';
    }
  }

  Widget _buildNavigationGrid(BuildContext context, bool isAdmin, String role) {
    final allCards = <_NavCardData>[
      _NavCardData('Sportifs', 'Gerer vos sportifs', Icons.sports_soccer, Colors.blue, '/sportifs',
          roles: ['Admin', 'Agent']),
      _NavCardData('Contrats', 'Gerer les contrats', Icons.description, Colors.green, '/contrats',
          roles: ['Admin', 'Agent']),
      _NavCardData('Mes Contrats', 'Voir mes contrats', Icons.description, Colors.green, '/contrats',
          roles: ['Sportif']),
      _NavCardData('Evenements', 'Agenda et RDV', Icons.event, Colors.orange, '/events'),
      _NavCardData('Messages', 'Conversations', Icons.message, Colors.purple, '/messages'),
      _NavCardData('Agences', 'Gerer les agences', Icons.business, Colors.indigo, '/agences',
          roles: ['Admin']),
      _NavCardData('Mandats', 'Mandats sportifs', Icons.handshake, Colors.teal, '/mandats',
          roles: ['Admin', 'Agent']),
      _NavCardData('Mes Mandats', 'Voir mes mandats', Icons.handshake, Colors.teal, '/mandats',
          roles: ['Sportif']),
      _NavCardData('Documents', 'Media et fichiers', Icons.folder, Colors.amber, '/media'),
      _NavCardData('Sante', 'Dossiers medicaux', Icons.medical_services, Colors.red, '/health',
          roles: ['Admin', 'Agent']),
      _NavCardData('Analyses', 'Analyses de match', Icons.analytics, Colors.deepPurple, '/analyse',
          roles: ['Admin', 'Agent']),
      _NavCardData('Actualites', 'News et infos', Icons.newspaper, Colors.cyan, '/news'),
      _NavCardData('Logs', 'Journal d\'activite', Icons.history, Colors.brown, '/logs',
          roles: ['Admin']),
    ];

    // Filter by role
    final visibleCards = allCards.where((card) {
      if (card.roles == null) return true;
      return isAdmin || card.roles!.contains(role);
    }).toList();

    // Filter by search
    final filteredCards = _searchQuery.isEmpty
        ? visibleCards
        : visibleCards.where((card) {
            return card.title.toLowerCase().contains(_searchQuery) ||
                card.subtitle.toLowerCase().contains(_searchQuery);
          }).toList();

    if (filteredCards.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Aucun resultat', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: filteredCards.length,
      itemBuilder: (context, index) {
        final card = filteredCards[index];
        return _NavCard(data: card, onTap: () => context.go(card.route));
      },
    );
  }
}

class _StatsRow extends StatelessWidget {
  final DashboardStats stats;
  final bool isAdmin;

  const _StatsRow({required this.stats, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _StatChip(label: 'Sportifs', count: stats.sportifsCount, icon: Icons.sports_soccer, color: Colors.blue),
          _StatChip(label: 'Contrats', count: stats.contratsCount, icon: Icons.description, color: Colors.green),
          _StatChip(label: 'Evenements', count: stats.eventsCount, icon: Icons.event, color: Colors.orange),
          _StatChip(label: 'Mandats', count: stats.mandatsCount, icon: Icons.handshake, color: Colors.teal),
          if (isAdmin)
            _StatChip(label: 'Agences', count: stats.agencesCount, icon: Icons.business, color: Colors.indigo),
          _StatChip(label: 'Actualites', count: stats.newsCount, icon: Icons.newspaper, color: Colors.cyan),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  const _StatChip({required this.label, required this.count, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

class _NavCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  final List<String>? roles;

  _NavCardData(this.title, this.subtitle, this.icon, this.color, this.route, {this.roles});
}

class _NavCard extends StatelessWidget {
  final _NavCardData data;
  final VoidCallback onTap;

  const _NavCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(data.icon, size: 36, color: data.color),
              const SizedBox(height: 8),
              Text(
                data.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                data.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
