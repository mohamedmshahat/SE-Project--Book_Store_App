import 'package:flutter/material.dart';

import '../app_state.dart';
import '../app_theme.dart';
import '../models.dart';
import '../widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['All', 'Fiction', 'Non-fiction', 'Kids'];
  String _category = 'All';
  String _query = '';

  late final Stream<List<Book>> _booksStream = appState.watchBooks();

  List<Book> _filter(List<Book> all) {
    final q = _query.trim().toLowerCase();
    return all.where((b) {
      final inCategory = _category == 'All' || b.category == _category;
      final matches = q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q);
      return inCategory && matches;
    }).toList();
  }

  // AuthGate switches to the Login screen as soon as the user signs out.
  void _logout() => appState.logout();

  Future<void> _seed() async {
    try {
      await appState.db.seedSampleBooks();
    } catch (_) {
      if (!mounted) return;
      showMessage(context,
          'Could not add books. Only admin accounts can do this (see the Firebase setup steps).');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final firstName = appState.userName.split(' ').first;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pagebound'),
            actions: [
              IconButton(
                tooltip: 'Cart',
                onPressed: () => Navigator.pushNamed(context, '/cart'),
                icon: Badge(
                  label: Text('${appState.cartCount}'),
                  isLabelVisible: appState.cartCount > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
              IconButton(
                tooltip: 'My orders',
                onPressed: () => Navigator.pushNamed(context, '/orders'),
                icon: const Icon(Icons.receipt_long_outlined),
              ),
              IconButton(
                tooltip: 'Log out',
                onPressed: _logout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: StreamBuilder<List<Book>>(
            stream: _booksStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Could not load books.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snapshot.data!;
              if (all.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('The store has no books yet',
                            style: textTheme.bodyMedium),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _seed,
                          child: const Text('Load sample books'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final list = _filter(all);
              return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text('Hello, $firstName', style: textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text('What will you read next?',
                  style: textTheme.headlineMedium),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search title or author',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final c = _categories[i];
                    final selected = c == _category;
                    return ChoiceChip(
                      label: Text(c),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = c),
                      selectedColor: AppTheme.primaryColor,
                      backgroundColor: const Color(0xFFEFE9DC),
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textColor,
                      ),
                    );
                  },
                ),
              ),
              if (_category == 'All' && _query.isEmpty) ...[
                const SizedBox(height: 20),
                _StaffPick(book: all.first),
              ],
              const SizedBox(height: 22),
              Text(_query.isEmpty ? 'Trending now' : 'Results',
                  style: textTheme.titleLarge),
              const SizedBox(height: 12),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('No books found', style: textTheme.bodyMedium),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: list.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 18,
                    childAspectRatio: 0.6,
                  ),
                  itemBuilder: (_, i) => _BookCard(book: list[i]),
                ),
            ],
          );
            },
          ),
        );
      },
    );
  }
}

class _StaffPick extends StatelessWidget {
  final Book book;
  const _StaffPick({required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STAFF PICK',
                  style: TextStyle(
                      fontSize: 12, letterSpacing: 1, color: Color(0xFFCFE6E4)),
                ),
                const SizedBox(height: 6),
                Text(
                  book.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/book', arguments: book),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryColor,
                    minimumSize: const Size(0, 44),
                  ),
                  child: const Text('View book'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCFE6E4)),
            ),
            child: BookCover(book: book, width: 84, height: 122, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final Book book;
  const _BookCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.pushNamed(context, '/book', arguments: book),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: BookCover(book: book, fontSize: 18)),
          const SizedBox(height: 8),
          Text(book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyLarge?.copyWith(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          Text(book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(fontSize: 12)),
          Text(money(book.prices[BookFormat.paperback]!),
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor)),
        ],
      ),
    );
  }
}
