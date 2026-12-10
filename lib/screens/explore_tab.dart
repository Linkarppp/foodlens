import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../models/user_model.dart';
import '../resep_repository.dart';
import '../widgets/recipe_image.dart';

class ExploreTab extends StatefulWidget {
  final ResepRepository repo;
  final UserModel userModel;
  final Function(Resep) onRecipeTap;

  const ExploreTab({
    super.key,
    required this.repo,
    required this.userModel,
    required this.onRecipeTap,
  });

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  List<Resep> _filteredRecipes = [];

  final List<String> _categories = [
    'Semua',
    'Ayam',
    'Cumi',
    'Ikan',
    'Kambing',
    'Kepiting',
    'Kerang',
    'Sapi',
    'Sayuran',
    'Tahu',
    'Telur',
    'Tempe',
    'Udang',
  ];

  static const Map<String, String> _categoryEmojis = {
    'ayam': '🍗',
    'cumi': '🦑',
    'ikan': '🐟',
    'kambing': '🍖',
    'kepiting': '🦀',
    'kerang': '🦪',
    'sapi': '🥩',
    'sayuran': '🥬',
    'tahu': '🧈',
    'tempe': '🥢',
    'telur': '🍳',
    'udang': '🦐',
  };

  @override
  void initState() {
    super.initState();
    _applyFilter();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    setState(() {
      _filteredRecipes = widget.repo.search(
        _searchController.text,
        kategori: _selectedCategory,
        limit: 50,
      );
    });
  }

  static String _kapitalAwal(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Jelajah Resep',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _applyFilter(),
              decoration: InputDecoration(
                hintText: 'Cari nama masakan atau bahan...',
                prefixIcon: const Icon(PhosphorIcons.magnifyingGlass, size: 18),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(PhosphorIcons.x, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilter();
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final kat = _categories[idx];
                final isSelected =
                    _selectedCategory.toLowerCase() == kat.toLowerCase();

                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = kat);
                    _applyFilter();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      kat,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _filteredRecipes.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada resep yang sesuai',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 230,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.74,
                    ),
                    itemCount: _filteredRecipes.length,
                    itemBuilder: (context, idx) {
                      final r = _filteredRecipes[idx];
                      return _buildRecipeGridItem(r);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeGridItem(Resep r) {
    final emoji = _categoryEmojis[r.kategori.toLowerCase()] ?? '🥘';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => widget.onRecipeTap(r),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: RecipeImage(
                          imageUrl: r.gambar,
                          kategori: r.kategori,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                PhosphorIcons.heartFill,
                                size: 11,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${r.loves}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _kapitalAwal(r.kategori),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  r.judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${r.bahan.length} bahan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Lihat Resep',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnimatedBuilder(
                      animation: widget.userModel,
                      builder: (context, _) {
                        final isFav = widget.userModel.isFavorite(r);
                        return InkWell(
                          onTap: () => widget.userModel.toggleFavorite(r),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Icon(
                              isFav
                                  ? PhosphorIcons.heartFill
                                  : PhosphorIcons.heart,
                              size: 14,
                              color: isFav
                                  ? AppColors.accent
                                  : AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
