import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:just_audio/just_audio.dart';

import '../providers/audio_provider.dart';
import '../providers/equalizer_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../tabs/albums_tab.dart';
import '../tabs/artists_tab.dart';
import '../tabs/favourites_tab.dart';
import '../tabs/folders_tab.dart';
import '../tabs/playlists_tab.dart';
import '../tabs/tracks_tab.dart';
import '../tabs/videos_tab.dart';
import '../widgets/mini_player.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  final _tabs = const [
    Tab(text: 'Favourites'),
    Tab(text: 'Playlists'),
    Tab(text: 'Tracks'),
    Tab(text: 'Albums'),
    Tab(text: 'Artists'),
    Tab(text: 'Folders'),
    Tab(text: 'Videos'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: 2, // Start on Tracks
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // When the player becomes ready, attach EQ to the audio session.
    // androidAudioSessionId is a plain getter in just_audio 0.9.x.
    ref.listen(processingStateProvider, (_, asyncVal) {
      asyncVal.whenData((state) async {
        if (state != ProcessingState.ready) return;
        final player = ref.read(audioPlayerProvider);
        final sessionId = player.androidAudioSessionId;
        if (sessionId == null) return;
        final eqService = ref.read(equalizerServiceProvider);
        final settings = ref.read(settingsProvider);
        await eqService.init(sessionId);
        await eqService.applyAll(
          enabled: settings.eqEnabled,
          bands: settings.customEqBands,
          bassBoost: settings.customBassBoost,
        );
      });
    });

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildAppBar(context),
            _buildTabBar(context),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  FavouritesTab(),
                  PlaylistsTab(),
                  TracksTab(),
                  AlbumsTab(),
                  ArtistsTab(),
                  FoldersTab(),
                  VideosTab(),
                ],
              ),
            ),
            const MiniPlayer(),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
      child: Row(
        children: [
          // Logo and title
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'M',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.primary,
                    fontFamily: 'Nunito',
                  ),
                ),
                TextSpan(
                  text: 'uzica',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Nunito',
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.search_rounded, size: 26),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 24),
            onSelected: (value) {
              if (value == 'settings') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              } else if (value == 'rescan') {
                ref.read(libraryProvider.notifier).scanLibraryFromQuery();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_rounded, size: 18),
                    SizedBox(width: 12),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'rescan',
                child: Row(
                  children: [
                    Icon(Icons.refresh_rounded, size: 18),
                    SizedBox(width: 12),
                    Text('Rescan Library'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: _tabs,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    );
  }
}

