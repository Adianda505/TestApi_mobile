// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/article.dart';
import 'package:football_news_app/services/api_services.dart';
import '../widgets/news_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Article>> _futureArticles;
  String _currentQuery = 'football'; // Query default untuk berita sepak bola
  String _currentCategory = '';
  TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Semua', 
    'Liga Primer', 
    'La Liga', 
    'Serie A', 
    'Bundesliga'
  ];

  @override
  void initState() {
    super.initState();
    _futureArticles = ApiService().fetchArticles(query: _currentQuery);
  }

  void _searchArticles(String query) {
    setState(() {
      _currentQuery = query.isEmpty ? 'football' : query;
      _futureArticles = ApiService().fetchArticles(
        query: _currentQuery, 
        category: _currentCategory
      );
    });
  }

  void _filterByCategory(String category) {
    String query = 'football'; // Pastikan tetap fokus ke sepak bola

    if (category == 'Semua') {
      _currentCategory = '';
    } else {
      // Gunakan nama liga sebagai filter
      _currentCategory = category.toLowerCase().replaceAll(' ', '+'); 
      query = '${_currentCategory} ${query}'; 
    }

    setState(() {
      _futureArticles = ApiService().fetchArticles(
        query: query,
        category: _currentCategory,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Berita Sepak Bola'),
        backgroundColor: Colors.blue[900], // Warna khas sepak bola/olahraga
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Fitur Search
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berita...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _searchArticles('football'); // Reset ke default
                  },
                ),
              ),
              onSubmitted: _searchArticles,
            ),
          ),

          // Fitur Filter Kategori (Chips)
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = (_currentCategory == '' && category == 'Semua') || 
                                   (_currentCategory.contains(category.toLowerCase().replaceAll(' ', '+')));
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        _filterByCategory(category);
                      }
                    },
                    selectedColor: Colors.blue[100],
                  ),
                );
              },
            ),
          ),
          const Divider(),

          // List Berita
          Expanded(
            child: FutureBuilder<List<Article>>(
              future: _futureArticles,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}. Pastikan API Key Anda benar.'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Tidak ada berita ditemukan.'));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      return NewsCard(article: snapshot.data![index]);
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}