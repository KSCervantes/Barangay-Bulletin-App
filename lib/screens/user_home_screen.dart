import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/supabase_service.dart';
import '../models/post_model.dart';
import '../widgets/post_card.dart';
import '../theme_provider.dart';
import 'login_screen.dart';
import 'contact_support_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({Key? key}) : super(key: key);

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  List<Post> posts = [];
  bool loading = true;
  String filter = 'All';
  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Future<void> loadPosts() async {
    setState(() => loading = true);
    final data = await SupabaseService.fetchPosts();
    posts = data.map((e) => Post.fromMap(e)).toList();
    setState(() => loading = false);
  }

  Future<void> searchPosts() async {
    final keyword = searchController.text.trim();
    if (keyword.isNotEmpty) {
      setState(() => loading = true);
      final results = await SupabaseService.searchPosts(keyword);
      setState(() {
        posts = results.map((e) => Post.fromMap(e)).toList();
        loading = false;
      });
    } else {
      loadPosts();
    }
  }

  void _clearSearch() {
    searchController.clear();
    loadPosts();
  }

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  @override
  void dispose() {
    searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final colorScheme = Theme.of(context).colorScheme;

    List<Post> filteredPosts =
        filter == 'All'
            ? posts
            : posts.where((p) => p.category == filter).toList();

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.15),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset('assets/images/ogol.png', fit: BoxFit.cover),
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          'Community Bulletin',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: colorScheme.onSurface,
            ),
            tooltip:
                isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () => themeProvider.toggleTheme(!isDarkMode),
          ),
          IconButton(
            icon: Icon(Icons.account_circle, color: colorScheme.onSurface),
            tooltip: 'Login to your account',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
          ),
        ],
        backgroundColor: colorScheme.surface,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Search and filter section
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Search posts...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: colorScheme.primary,
                        ),
                        suffixIcon:
                            searchController.text.isNotEmpty
                                ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: colorScheme.primary,
                                  ),
                                  onPressed: _clearSearch,
                                )
                                : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: colorScheme.outline,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: colorScheme.outline.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: colorScheme.surfaceVariant.withOpacity(0.3),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                      ),
                      onSubmitted: (_) => searchPosts(),
                      textInputAction: TextInputAction.search,
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8, left: 4),
                            child: Text(
                              'Filter:',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: colorScheme.onSurface.withOpacity(0.8),
                              ),
                            ),
                          ),
                          for (final category in [
                            'All',
                            'Announcement',
                            'Event',
                            'Emergency',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                selected: filter == category,
                                label: Text(
                                  category,
                                  style: TextStyle(
                                    fontWeight:
                                        filter == category
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                    color:
                                        filter == category
                                            ? colorScheme.onPrimary
                                            : colorScheme.onSurface,
                                  ),
                                ),
                                avatar: Icon(
                                  _getCategoryIcon(category),
                                  size: 16,
                                  color:
                                      filter == category
                                          ? colorScheme.onPrimary
                                          : colorScheme.primary,
                                ),
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => filter = category);
                                  }
                                },
                                selectedColor: colorScheme.primary,
                                backgroundColor: colorScheme.surfaceVariant,
                                shape: StadiumBorder(
                                  side: BorderSide(
                                    color:
                                        filter == category
                                            ? Colors.transparent
                                            : colorScheme.outline.withOpacity(
                                              0.3,
                                            ),
                                    width: 1,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!loading && searchController.text.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: colorScheme.surfaceVariant.withOpacity(0.3),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Found ${filteredPosts.length} results for "${searchController.text}"',
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.7),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _clearSearch,
                        child: const Text('Clear'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          minimumSize: const Size(0, 36),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child:
                    loading
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Loading posts...',
                                style: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        )
                        : filteredPosts.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                          onRefresh: loadPosts,
                          color: colorScheme.primary,
                          child: ListView.builder(
                            controller: _scrollController,
                            itemCount: filteredPosts.length,
                            padding: const EdgeInsets.only(bottom: 16),
                            itemBuilder: (context, index) {
                              final post = filteredPosts[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: PostCard(post: post, isAdmin: false),
                              );
                            },
                          ),
                        ),
              ),
            ],
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: _buildContactSupportFooter(),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return Icons.article;
      case 'Announcement':
        return Icons.campaign;
      case 'Event':
        return Icons.event;
      case 'Emergency':
        return Icons.warning;
      default:
        return Icons.article;
    }
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                filter == 'All' ? Icons.search_off : _getCategoryIcon(filter),
                size: 56,
                color: colorScheme.primary.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              filter == 'All' ? 'No posts found' : 'No $filter posts available',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              searchController.text.isNotEmpty
                  ? 'No results match your search criteria'
                  : 'Try a different category or check back later',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (searchController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear Search'),
                      onPressed: _clearSearch,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                  onPressed: loadPosts,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),

            // Contact support in empty state
            const SizedBox(height: 40),
            _buildContactSupportFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSupportFooter() {
    final colorScheme = Theme.of(context).colorScheme;

    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactSupportScreen()),
        );
      },
      label: const Text('Need Help?'),
      icon: const Icon(Icons.support_agent),
      backgroundColor: colorScheme.secondary,
      foregroundColor: colorScheme.onSecondary,
      elevation: 4,
    );
  }
}
