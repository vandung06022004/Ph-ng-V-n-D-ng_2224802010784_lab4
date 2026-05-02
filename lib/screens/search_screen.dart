// lib/screens/search_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../services/storage_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final StorageService _storage = StorageService();
  late TabController _tabController;

  List<String> _recentSearches = [];
  List<String> _favoriteCities = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final recents = await _storage.getRecentSearches();
    final favorites = await _storage.getFavoriteCities();
    setState(() {
      _recentSearches = recents;
      _favoriteCities = favorites;
    });
  }

  Future<void> _search(String cityName) async {
    if (cityName.trim().isEmpty) return;

    setState(() => _isLoading = true);
    final provider = context.read<WeatherProvider>();

    await provider.fetchWeatherByCity(cityName.trim());

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (provider.state == WeatherState.loaded) {
      Navigator.pop(context);
    } else {
      _showError(provider.errorMessage);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _toggleFavorite(String city) async {
    List<String> favs = List.from(_favoriteCities);
    if (favs.contains(city)) {
      favs.remove(city);
    } else {
      if (favs.length >= 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tối đa 5 thành phố yêu thích')),
        );
        return;
      }
      favs.add(city);
    }
    await _storage.saveFavoriteCities(favs);
    setState(() => _favoriteCities = favs);
  }

  Future<void> _clearRecents() async {
    await _storage.clearRecentSearches();
    setState(() => _recentSearches = []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a1a2e),
        elevation: 0,
        title: const Text('Tìm kiếm thành phố',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Gần đây'),
            Tab(text: 'Yêu thích ⭐'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1a1a2e),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Nhập tên thành phố...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.white54),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: Colors.white54),
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white12,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: _search,
                  ),
                ),
                const SizedBox(width: 10),
                if (_isLoading)
                  const SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                else
                  ElevatedButton(
                    onPressed: () => _search(_controller.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                    child:
                        const Text('Tìm', style: TextStyle(color: Colors.white)),
                  ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRecentTab(),
                _buildFavoriteTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTab() {
    if (_recentSearches.isEmpty) {
      return _buildEmptyTab(
          Icons.history, 'Chưa có lịch sử tìm kiếm');
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_recentSearches.length} thành phố gần đây',
                  style: const TextStyle(color: Colors.white54)),
              TextButton(
                onPressed: _clearRecents,
                child: const Text('Xóa tất cả',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _recentSearches.length,
            itemBuilder: (ctx, i) =>
                _cityTile(_recentSearches[i], Icons.history),
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteTab() {
    if (_favoriteCities.isEmpty) {
      return _buildEmptyTab(Icons.star_border, 'Chưa có thành phố yêu thích\nThêm bằng cách nhấn ⭐');
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: _favoriteCities.length,
      itemBuilder: (ctx, i) =>
          _cityTile(_favoriteCities[i], Icons.star, isFavorite: true),
    );
  }

  Widget _cityTile(String city, IconData icon, {bool isFavorite = false}) {
    final isFav = _favoriteCities.contains(city);
    return ListTile(
      leading: Icon(icon, color: isFavorite ? Colors.amber : Colors.white38),
      title:
          Text(city, style: const TextStyle(color: Colors.white, fontSize: 16)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              isFav ? Icons.star : Icons.star_border,
              color: isFav ? Colors.amber : Colors.white38,
            ),
            onPressed: () => _toggleFavorite(city),
          ),
          const Icon(Icons.chevron_right, color: Colors.white38),
        ],
      ),
      onTap: () => _search(city),
    );
  }

  Widget _buildEmptyTab(IconData icon, String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.white24),
          const SizedBox(height: 16),
          Text(msg,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white38, fontSize: 16)),
        ],
      ),
    );
  }
}
