import 'package:flutter/material.dart';
import 'package:warcraft_flutter_components/warcraft_flutter_components.dart';

void main() {
  runApp(const WarcraftDemoApp());
}

class WarcraftDemoApp extends StatelessWidget {
  const WarcraftDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warcraft Components Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: false,
        colorScheme: ColorScheme.fromSeed(
          seedColor: WarcraftColors.amber400,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0E0A),
      ),
      home: const WarcraftHome(),
    );
  }
}

class WarcraftHome extends StatefulWidget {
  const WarcraftHome({super.key});

  @override
  State<WarcraftHome> createState() => _WarcraftHomeState();
}

class _WarcraftHomeState extends State<WarcraftHome> {
  bool _rememberMe = true;
  int _feedPage = 2;
  int _sectionIndex = 0;
  bool _isLoggedIn = false;
  String? _loginError;
  String _feedFilter = 'All';
  bool _isFeedLoading = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _WarcraftBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _SectionTabs(
                              labels: const ['Login', 'Profile', 'Feed'],
                              index: _sectionIndex,
                              enabled: [
                                true,
                                _isLoggedIn,
                                _isLoggedIn,
                              ],
                              onChanged: (value) {
                                _handleTabChange(context, value);
                              },
                              onBlocked: () {
                                _showLoginRequired(context);
                              },
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: Center(
                                child: IndexedStack(
                                  index: _sectionIndex,
                                  children: [
                                  _LoginPanel(
                                    emailController: _emailController,
                                    passwordController: _passwordController,
                                    rememberMe: _rememberMe,
                                    onRememberChanged: (value) {
                                      setState(() => _rememberMe = value);
                                    },
                                    errorText: _loginError,
                                    onLogin: _handleLogin,
                                  ),
                                  _ProfilePanel(
                                    onLogout: _handleLogout,
                                  ),
                                  _FeedPanel(
                                    currentPage: _feedPage,
                                    onPageChanged: (value) {
                                      setState(() => _feedPage = value);
                                    },
                                    filterLabel: _feedFilter,
                                    isLoading: _isFeedLoading,
                                    onFilterChanged: (value) {
                                      _applyFeedFilter(value);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildFooter(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Warcraft Portal',
          style: WarcraftTheme.baseTextStyle(context).copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: WarcraftColors.amber200,
            shadows: [
              Shadow(color: WarcraftColors.amber400.withAlpha(120), blurRadius: 12),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'A stitched experience built from warcraft_flutter_components.',
              style: WarcraftTheme.baseTextStyle(context).copyWith(
                fontSize: 13,
                color: WarcraftColors.textMuted,
              ),
            ),
            WarcraftBadge(
              size: WarcraftBadgeSize.sm,
              variant: WarcraftBadgeVariant.outline,
              child: Text(_isLoggedIn ? 'Logged In' : 'Guest'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        WarcraftBadge(
          shape: WarcraftBadgeShape.banner,
          size: WarcraftBadgeSize.sm,
          variant: WarcraftBadgeVariant.outline,
          child: const Text('Patch 10.2.1'),
        ),
        const SizedBox(width: 12),
        WarcraftBadge(
          size: WarcraftBadgeSize.sm,
          faction: WarcraftBadgeFaction.alliance,
          maxWidth: 240,
          child: const Text(
            'Alliance Wardens Online',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    String? error;
    if (email.isEmpty || !email.contains('@')) {
      error = 'Enter a valid battletag email.';
    } else if (password.length < 6) {
      error = 'Passphrase must be at least 6 characters.';
    }

    setState(() {
      _loginError = error;
      if (error == null) {
        _isLoggedIn = true;
        _sectionIndex = 1;
      }
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
      _sectionIndex = 0;
    });
  }

  Future<void> _applyFeedFilter(String value) async {
    setState(() {
      _feedFilter = value;
      _feedPage = 1;
      _isFeedLoading = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _isFeedLoading = false;
    });
  }

  void _handleTabChange(BuildContext context, int value) {
    if (value != 0 && !_isLoggedIn) {
      _showLoginRequired(context);
      return;
    }
    setState(() => _sectionIndex = value);
  }

  void _showLoginRequired(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Please log in to access Profile and Feed.',
          style: WarcraftTheme.baseTextStyle(context).copyWith(
            color: WarcraftColors.amber100,
          ),
        ),
        backgroundColor: const Color(0xFF1B130B),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _WarcraftBackground extends StatelessWidget {
  const _WarcraftBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B0E0A),
            Color(0xFF1B2416),
            Color(0xFF0A0B0A),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    WarcraftColors.humanBlue.withAlpha(80),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -80,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    WarcraftColors.amber400.withAlpha(80),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTabs extends StatelessWidget {
  const _SectionTabs({
    required this.labels,
    required this.index,
    required this.enabled,
    required this.onChanged,
    required this.onBlocked,
  });

  final List<String> labels;
  final int index;
  final List<bool> enabled;
  final ValueChanged<int> onChanged;
  final VoidCallback onBlocked;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(labels.length, (i) {
        final selected = i == index;
        final isEnabled = enabled.length > i ? enabled[i] : true;
        final button = WarcraftButton(
          variant: selected
              ? WarcraftButtonVariant.defaultVariant
              : WarcraftButtonVariant.frame,
          size: WarcraftButtonSize.sm,
          onPressed: isEnabled ? () => onChanged(i) : null,
          child: Text(labels[i]),
        );

        if (isEnabled) return button;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onBlocked,
          child: button,
        );
      }),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.emailController,
    required this.passwordController,
    required this.rememberMe,
    required this.onRememberChanged,
    required this.errorText,
    required this.onLogin,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final String? errorText;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SizedBox(
              height: constraints.maxHeight,
              child: WarcraftCard(
                minHeight: 0,
                maxWidth: 900,
                sliceInsets: const EdgeInsets.all(36),
                contentPadding: const EdgeInsets.fromLTRB(80, 60, 80, 56),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Welcome back, Commander',
                      textAlign: TextAlign.center,
                      style: WarcraftTheme.baseTextStyle(context).copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: WarcraftColors.cardForeground,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: WarcraftBadge(
                        size: WarcraftBadgeSize.sm,
                        faction: WarcraftBadgeFaction.horde,
                        maxWidth: 240,
                        child: Text('Dark Portal opens in 3 days'),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Center(
                      child: WarcraftLabel(text: 'Battletag', required: true),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: WarcraftInput(
                        controller: emailController,
                        hintText: 'commander@azeroth.com',
                        maxWidth: 240,
                        capWidth: 12,
                        textPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Center(
                      child: WarcraftLabel(text: 'Passphrase', required: true),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: WarcraftInput(
                        controller: passwordController,
                        hintText: '*********',
                        maxWidth: 240,
                        capWidth: 12,
                        textPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorText!,
                        textAlign: TextAlign.center,
                        style: WarcraftTheme.baseTextStyle(context).copyWith(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Center(
                      child: WarcraftCheckbox(
                        value: rememberMe,
                        faction: WarcraftFaction.human,
                        label: const Text('Keep me signed in on this device'),
                        onChanged: onRememberChanged,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        WarcraftButton(
                          onPressed: onLogin,
                          child: const Text('Enter the Citadel'),
                        ),
                        WarcraftButton(
                          variant: WarcraftButtonVariant.frame,
                          onPressed: () {},
                          child: const Text('Create New Hero'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Trusted realms receive priority queues and relic drops.',
                      textAlign: TextAlign.center,
                      style: WarcraftTheme.baseTextStyle(context).copyWith(
                        fontSize: 12,
                        color: WarcraftColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({
    required this.onLogout,
  });

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SizedBox(
              height: constraints.maxHeight,
              child: WarcraftCard(
                minHeight: 0,
                maxWidth: 900,
                sliceInsets: const EdgeInsets.all(36),
                contentPadding: const EdgeInsets.fromLTRB(80, 60, 80, 56),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WarcraftAvatar(
                          size: WarcraftAvatarSize.md,
                          faction: WarcraftFaction.elf,
                          image: const NetworkImage(
                            'https://imgs.search.brave.com/yRB60IbVz18HuRJx0lRpDclYdxOZp6VSH4pq6hAjtCE/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly93b3d2/ZW5kb3IuY29tL2Fw/cC91cGxvYWRzLzIw/MjMvMTEvWGFsYXRh/dGgtYmFubmVyLmpw/Zw',
                          ),
                          fallback: const Text('AE'),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Aeria Moonwhisper',
                                style: WarcraftTheme.baseTextStyle(context).copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: WarcraftColors.cardForeground,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: const [
                                  WarcraftBadge(
                                    size: WarcraftBadgeSize.sm,
                                    shape: WarcraftBadgeShape.shield,
                                    child: Text('Level 70'),
                                  ),
                                  WarcraftBadge(
                                    size: WarcraftBadgeSize.sm,
                                    faction: WarcraftBadgeFaction.alliance,
                                    child: Text('Night Elf'),
                                  ),
                                  WarcraftBadge(
                                    size: WarcraftBadgeSize.sm,
                                    variant: WarcraftBadgeVariant.secondary,
                                    child: Text('Druid Healer'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Realm: Elune\'s Reach - Covenant: Starsong Circle',
                                style: WarcraftTheme.baseTextStyle(context).copyWith(
                                  fontSize: 12,
                                  color: WarcraftColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const WarcraftLabel(text: 'Battle Journal'),
                    const SizedBox(height: 8),
                    const Center(
                      child: WarcraftTextarea(
                        hintText:
                            'Share your latest victories, rituals, or raid plans...',
                        maxLines: 4,
                        maxWidth: 546,
                        capWidth: 24,
                        textPadding: EdgeInsets.fromLTRB(28, 14, 28, 14),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        WarcraftButton(
                          onPressed: () {},
                          child: const Text('Update Journal'),
                        ),
                        WarcraftButton(
                          variant: WarcraftButtonVariant.frame,
                          onPressed: () {},
                          child: const Text('Edit Banner'),
                        ),
                        WarcraftButton(
                          variant: WarcraftButtonVariant.frame,
                          onPressed: onLogout,
                          child: const Text('Log Out'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FeedPanel extends StatelessWidget {
  const _FeedPanel({
    required this.currentPage,
    required this.onPageChanged,
    required this.filterLabel,
    required this.onFilterChanged,
    required this.isLoading,
  });

  final int currentPage;
  final ValueChanged<int> onPageChanged;
  final String filterLabel;
  final ValueChanged<String> onFilterChanged;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final items = [
      _FeedItem(
        title: 'Siege on the Crimson Hold',
        subtitle: 'Raid invite - Tonight at 20:00',
        tags: const ['Mythic', '25 Players', 'Voice Required'],
        actionLabel: 'Join Raid',
        accent: WarcraftBadgeFaction.horde,
        category: 'Raids',
      ),
      _FeedItem(
        title: 'Market Watch: Etherweave Rises',
        subtitle: 'Trade post - Updated 2 hours ago',
        tags: const ['Auction House', 'Crafting', 'Herbalism'],
        actionLabel: 'Review Prices',
        accent: WarcraftBadgeFaction.alliance,
        category: 'Trades',
      ),
      _FeedItem(
        title: 'Scouts Report from the Barrens',
        subtitle: 'World quest - 5 new objectives',
        tags: const ['Outdoor', 'Renown', 'Rewards'],
        actionLabel: 'View Map',
        accent: WarcraftBadgeFaction.none,
        category: 'World Quests',
      ),
    ];

    final filtered = filterLabel == 'All'
        ? items
        : items.where((item) => item.category == filterLabel).toList();
    const itemsPerPage = 2;
    final pageCount =
        filtered.isEmpty ? 1 : (filtered.length / itemsPerPage).ceil();
    final safePage = currentPage.clamp(1, pageCount);
    final startIndex = (safePage - 1) * itemsPerPage;
    final endIndex = (startIndex + itemsPerPage).clamp(0, filtered.length);
    final pageItems =
        filtered.isEmpty ? <_FeedItem>[] : filtered.sublist(startIndex, endIndex);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SizedBox(
              height: constraints.maxHeight,
              child: WarcraftCard(
                minHeight: 0,
                maxWidth: 900,
                sliceInsets: const EdgeInsets.all(36),
                contentPadding: const EdgeInsets.fromLTRB(52, 54, 52, 50),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        WarcraftDropdownMenu(
                          items: [
                            WarcraftMenuAction(
                              label: 'All',
                              onSelected: () => onFilterChanged('All'),
                            ),
                            WarcraftMenuAction(
                              label: 'Raids',
                              onSelected: () => onFilterChanged('Raids'),
                            ),
                            WarcraftMenuAction(
                              label: 'Trades',
                              onSelected: () => onFilterChanged('Trades'),
                            ),
                            WarcraftMenuAction(
                              label: 'World Quests',
                              onSelected: () => onFilterChanged('World Quests'),
                            ),
                          ],
                          child: IgnorePointer(
                            child: WarcraftButton(
                              variant: WarcraftButtonVariant.frame,
                              size: WarcraftButtonSize.sm,
                              onPressed: () {},
                              child: Text('Filter: $filterLabel'),
                            ),
                          ),
                        ),
                        if (isLoading)
                          const WarcraftSpinner(size: 24, strokeWidth: 3),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No updates match this filter.',
                          textAlign: TextAlign.center,
                          style: WarcraftTheme.baseTextStyle(context).copyWith(
                            color: WarcraftColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    for (final item in pageItems) ...[
                      _FeedCard(
                        title: item.title,
                        subtitle: item.subtitle,
                        tags: item.tags,
                        actionLabel: item.actionLabel,
                        accent: item.accent,
                      ),
                      if (item != pageItems.last) const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 16),
                    WarcraftPagination(
                      currentPage: safePage,
                      pageCount: pageCount,
                      onPageChanged: onPageChanged,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FeedItem {
  const _FeedItem({
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.actionLabel,
    required this.accent,
    required this.category,
  });

  final String title;
  final String subtitle;
  final List<String> tags;
  final String actionLabel;
  final WarcraftBadgeFaction accent;
  final String category;
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.actionLabel,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final List<String> tags;
  final String actionLabel;
  final WarcraftBadgeFaction accent;

  @override
  Widget build(BuildContext context) {
    return WarcraftCard(
      minHeight: 0,
      maxWidth: 860,
      sliceInsets: const EdgeInsets.all(34),
      contentPadding: const EdgeInsets.fromLTRB(60, 54, 60, 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: WarcraftTheme.baseTextStyle(context).copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: WarcraftColors.cardForeground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: WarcraftTheme.baseTextStyle(context).copyWith(
              fontSize: 12,
              color: WarcraftColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                WarcraftBadge(
                  size: WarcraftBadgeSize.sm,
                  faction: accent,
                  shape: WarcraftBadgeShape.shield,
                  child: Text(tag),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: WarcraftButton(
              variant: WarcraftButtonVariant.frame,
              onPressed: () {},
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
