import 'package:flutter/material.dart';
import 'detail_resep.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: kBackground,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: kOrange),
      ),
      home: const SearchResepPage(),
    ),
  );
}

const kOrange = Color(0xFFE86A33);
const kOrangeMuda = Color(0xFFFFE4B2);
const kBackground = Color(0xFFFDFBF7);
const kCardCream = Color(0xFFFBE7C6);
const kFont = Color(0xFF4A3428);
const kFontMuted = Color(0xFF8E7970);

class SearchRecipeItem {
  final String title;
  final String category;
  final String duration;
  final String price;
  final String servings;
  final String image;
  final List<Ingredient> ingredients;
  final List<String> steps;

  const SearchRecipeItem({
    required this.title,
    required this.category,
    required this.duration,
    required this.price,
    required this.servings,
    required this.image,
    this.ingredients = const [],
    this.steps = const [],
  });

  // [PERUBAHAN] Konversi item pencarian ke Recipe untuk DetailResepPage
  Recipe toRecipe() {
    return Recipe(
      title: title,
      image: image,
      duration: duration,
      price: price,
      servings: servings,
      ingredients: ingredients.isNotEmpty
          ? ingredients
          : const [
              Ingredient('Bahan utama', 'Secukupnya'),
              Ingredient('Bumbu pelengkap', 'Secukupnya'),
            ],
      steps: steps.isNotEmpty
          ? steps
          : const [
              'Siapkan seluruh bahan dan bumbu.',
              'Masak hingga matang dan sajikan hangat.',
            ],
    );
  }
}

class SearchResepPage extends StatefulWidget {
  // [PERUBAHAN] Dual-mode:
  // - false (dari HomePage): klik kartu membuka DetailResepPage
  // - true (dari JadwalPage): klik kartu mengembalikan SearchRecipeItem ke jadwal
  final bool isPickingForSchedule;
  final String? slotLabel;

  const SearchResepPage({
    super.key,
    this.isPickingForSchedule = false,
    this.slotLabel,
  });

  @override
  State<SearchResepPage> createState() => _SearchResepPageState();
}

class _SearchResepPageState extends State<SearchResepPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = const [
    'Semua',
    'Sayuran',
    'Ayam',
    'Sup',
    'Telur',
  ];

  String _selectedCategory = 'Semua';
  String _query = '';
  final Set<String> _favorites = {'Telur Balado'};

  final List<SearchRecipeItem> _recipes = const [
    SearchRecipeItem(
      title: 'Telur Balado',
      category: 'Telur',
      duration: '20 Menit',
      price: 'Rp 25.000',
      servings: '3 Porsi',
      image: 'assets/images/telur_balado.jpg',
    ),
    SearchRecipeItem(
      title: 'Nasi Goreng Kampung',
      category: 'Telur',
      duration: '20 Menit',
      price: 'Rp 15.000',
      servings: '2 Porsi',
      image: 'assets/images/nasi_goreng.jpg',
    ),
    SearchRecipeItem(
      title: 'Ayam Kecap Manis',
      category: 'Ayam',
      duration: '40 Menit',
      price: 'Rp 28.000',
      servings: '3 Porsi',
      image: 'assets/images/ayam_kecap.jpg',
    ),
    SearchRecipeItem(
      title: 'Sup Ayam Hangat',
      category: 'Sup',
      duration: '30 Menit',
      price: 'Rp 24.000',
      servings: '3 Porsi',
      image: 'assets/images/sup_ayam.jpg',
    ),
    SearchRecipeItem(
      title: 'Tumis Kangkung Terasi',
      category: 'Sayuran',
      duration: '15 Menit',
      price: 'Rp 12.000',
      servings: '2 Porsi',
      image: 'assets/images/tumis_kangkung.jpg',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SearchRecipeItem> get _filteredRecipes {
    return _recipes.where((item) {
      final matchCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final matchQuery =
          _query.isEmpty ||
          item.title.toLowerCase().contains(_query.toLowerCase());
      return matchCategory && matchQuery;
    }).toList();
  }

  // [PERUBAHAN] Buka DetailResepPage dulu saat mode jadwal, lalu kembali membawa item jika dipilih
  Future<void> _onCardTap(SearchRecipeItem item) async {
    if (widget.isPickingForSchedule) {
      final shouldPick = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => DetailResepPage(
            recipe: item.toRecipe(),
            isPickingForSchedule: true,
            slotLabel: widget.slotLabel,
          ),
        ),
      );

      if (shouldPick == true && mounted) {
        Navigator.pop(context, item);
      }
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailResepPage(recipe: item.toRecipe()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredRecipes;

    return Scaffold(
      backgroundColor: kBackground,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'Resep tidak ditemukan',
                      style: TextStyle(color: kFontMuted, fontSize: 14),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isFav = _favorites.contains(item.title);
                      return _RecipeSearchCard(
                        item: item,
                        isFavorite: isFav,
                        onTap: () => _onCardTap(item),
                        onFavoriteTap: () {
                          setState(() {
                            if (isFav) {
                              _favorites.remove(item.title);
                            } else {
                              _favorites.add(item.title);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // [PERUBAHAN] Sesuaikan hint pencarian saat sedang memilih menu untuk slot jadwal
    final hintText = widget.isPickingForSchedule && widget.slotLabel != null
        ? 'Pilih menu untuk ${widget.slotLabel}...'
        : 'Cari resep makanan...';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kOrange, kOrangeMuda, kBackground],
          stops: [0.0, 0.75, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 0, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back, color: kFont, size: 24),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 18),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) =>
                            setState(() => _query = val.trim()),
                        style: const TextStyle(color: kFont, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: hintText,
                          hintStyle: const TextStyle(
                            color: kFontMuted,
                            fontSize: 15,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: kFontMuted,
                            size: 24,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 8, right: 18),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = category == _selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? kOrange : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            color: selected ? Colors.white : kOrange,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeSearchCard extends StatelessWidget {
  final SearchRecipeItem item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const _RecipeSearchCard({
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kCardCream,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                item.image,
                width: 138,
                height: 92,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 138,
                  height: 92,
                  color: kOrangeMuda,
                  child: const Icon(Icons.restaurant, color: kOrange, size: 32),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            color: kFont,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onFavoriteTap,
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, color: kOrange, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        item.duration,
                        style: const TextStyle(
                          color: kFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.monetization_on_outlined,
                        color: kOrange,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.price,
                        style: const TextStyle(
                          color: kFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}