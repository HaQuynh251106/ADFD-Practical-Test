import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const _apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8081',
);

void main() {
  runApp(const TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TASC Travel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff7055dd)),
        scaffoldBackgroundColor: const Color(0xfffaf9ff),
      ),
      home: const HomePage(),
    );
  }
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String location;
  final double rating;
  final String imageUrl;

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'] as int,
      name: json['name'] as String,
      location: json['location'] as String,
      rating: (json['rating'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
    );
  }
}

class PlaceApi {
  Future<List<Place>> getAllPlace() async {
    final response = await http.get(
      Uri.parse('$_apiBaseUrl/api/places/getAllPlace'),
    );
    if (response.statusCode != 200) {
      throw Exception('API returned ${response.statusCode}');
    }
    final items = jsonDecode(response.body) as List<dynamic>;
    return items
        .map((item) => Place.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = PlaceApi();
  final _favorites = <int>{};
  late Future<List<Place>> _placesFuture;
  String _searchText = '';
  int _selectedCategory = 2;

  @override
  void initState() {
    super.initState();
    _placesFuture = _api.getAllPlace();
  }

  void _reload() {
    setState(() => _placesFuture = _api.getAllPlace());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: SizedBox(
            width: constraints.maxWidth > 430 ? 430 : constraints.maxWidth,
            height: constraints.maxHeight,
            child: SafeArea(
              child: FutureBuilder<List<Place>>(
                future: _placesFuture,
                builder: (context, snapshot) {
                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _header()),
                      SliverToBoxAdapter(child: _categories()),
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20, 22, 20, 12),
                          child: Text(
                            'Popular Destinations',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      _buildPlaces(snapshot),
                      const SliverToBoxAdapter(child: SizedBox(height: 26)),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Align(
        alignment: Alignment.center,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: NavigationBar(
            height: 64,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xffeee9ff),
            selectedIndex: 0,
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            onDestinationSelected: (_) {},
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
              NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      width: double.infinity,
      height: 218,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            height: 176,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff9a67ec), Color(0xff5f50cf)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hi Guy!', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w800)),
                SizedBox(height: 7),
                Text('Where are you going next?', style: TextStyle(color: Color(0xffeeeaff), fontSize: 15)),
              ],
            ),
          ),
          Positioned(
            top: 136,
            left: 20,
            right: 20,
            child: Material(
              elevation: 7,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(15),
              child: TextField(
                onChanged: (value) => setState(() => _searchText = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search your destination',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories() {
    const categories = [
      (Icons.location_city_outlined, 'Hotels', Color(0xffffeadf), Color(0xffffa56d)),
      (Icons.flight, 'Flights', Color(0xffffe1e6), Color(0xffff7e87)),
      (Icons.hiking_outlined, 'All', Color(0xffdaf4f1), Color(0xff51cdbf)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(categories.length, (index) {
          final category = categories[index];
          final selected = index == _selectedCategory;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 2 ? 0 : 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _selectedCategory = index),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: double.infinity,
                      height: 74,
                      decoration: BoxDecoration(
                        color: category.$3,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: selected
                            ? [BoxShadow(color: category.$4.withValues(alpha: .17), blurRadius: 7, offset: const Offset(0, 3))]
                            : null,
                      ),
                      child: Icon(category.$1, color: category.$4, size: 25),
                    ),
                    const SizedBox(height: 7),
                    Text(category.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPlaces(AsyncSnapshot<List<Place>> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.hasError) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 46),
                const SizedBox(height: 10),
                const Text('Không thể tải dữ liệu điểm đến.', textAlign: TextAlign.center),
                const SizedBox(height: 10),
                FilledButton(onPressed: _reload, child: const Text('Thử lại')),
              ],
            ),
          ),
        ),
      );
    }

    final places = snapshot.data!
        .where((place) => place.name.toLowerCase().contains(_searchText) || place.location.toLowerCase().contains(_searchText))
        .toList();
    if (places.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('Không tìm thấy điểm đến phù hợp.')),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _PlaceCard(
            place: places[index],
            isFavorite: _favorites.contains(places[index].id),
            onFavorite: () => setState(() {
              _favorites.contains(places[index].id)
                  ? _favorites.remove(places[index].id)
                  : _favorites.add(places[index].id);
            }),
          ),
          childCount: places.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 13,
          crossAxisSpacing: 13,
          childAspectRatio: .95,
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.isFavorite, required this.onFavorite});

  final Place place;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      surfaceTintColor: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            place.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xffe5def8),
              child: Icon(Icons.image_outlined, size: 42, color: Color(0xff7055dd)),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
                stops: [.45, 1],
              ),
            ),
          ),
          Positioned(
            top: 5,
            right: 5,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 38, height: 38),
              onPressed: onFavorite,
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.redAccent, size: 27),
            ),
          ),
          Positioned(
            left: 10,
            right: 8,
            bottom: 9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                Text(place.location, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xffffc629), size: 18),
                    Text(' ${place.rating.toStringAsFixed(1)}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
