import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:news_app/controllers/news_controller.dart';
import 'package:news_app/routes/app_pages.dart';
import 'package:news_app/utils/app_colors.dart';
import 'package:news_app/widgets/news_card.dart';
// import 'package:news_app/widgets/category_chip.dart'; // Sudah tidak digunakan
import 'package:news_app/widgets/loading_shimmer.dart';

class HomeView extends GetView<NewsController> {
  @override
  Widget build(BuildContext context) {
    // Menambahkan logika responsif seperti contoh
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      // Buat Scaffold transparan
      backgroundColor: Colors.transparent,
      // Gunakan extendBodyBehindAppBar agar gradien masuk ke area AppBar
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: Text(
          'News App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, // Ubah warna teks
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white), // Ubah warna ikon
            onPressed: () => _showSearchDialog(context, isSmallScreen),
          ),
        ],
        elevation: 0, // Hilangkan bayangan
        backgroundColor: Colors.transparent, // Buat AppBar transparan
      ),
      // Tambahkan Container dengan gradien sebagai body
      body: Container(
        // Dekorasi Gradien
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.8), // Asumsi AppColors.primary adalah biru
              Colors.purple.shade400
            ],
          ),
        ),
        // Gunakan SafeArea agar konten tidak tertimpa status bar
        child: SafeArea(
          bottom: false, // Jangan beri padding di bawah
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul "Categories"
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: isSmallScreen ? 15 : 20,
                  horizontal: isSmallScreen ? 10 : 15,
                ),
                child: Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 22 : 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              // Categories ListView (Gaya Glassmorphism)
              Container(
                height: isSmallScreen ? 60 : 70, // Disesuaikan untuk teks saja
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 10 : 15),
                  itemCount: controller.categories.length,
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    final itemWidth = isSmallScreen ? 110.0 : 130.0;
                    final fontSize = isSmallScreen ? 14.0 : 16.0;

                    return Obx(
                      () {
                        final isSelected = controller.selectedCategory == category;
                        return GestureDetector(
                          onTap: () => controller.selectCategory(category),
                          child: Container(
                            width: itemWidth,
                            margin: EdgeInsets.symmetric(
                              horizontal: isSmallScreen ? 6 : 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withOpacity(0.4)
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: Colors.white.withOpacity(0.3)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                category.capitalize ?? category,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: fontSize,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Judul "Latest News"
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: isSmallScreen ? 15 : 20,
                  horizontal: isSmallScreen ? 10 : 15,
                ),
                child: Text(
                  'Latest News',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 22 : 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // News List (Expanded agar mengisi sisa ruang)
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 300),
                  child: Obx(() {
                    if (controller.isLoading) {
                      return KeyedSubtree(
                        key: ValueKey('loading'),
                        child: LoadingShimmer(),
                      );
                    }

                    if (controller.error.isNotEmpty) {
                      return _buildErrorWidget(
                          key: ValueKey('error'), isSmallScreen: isSmallScreen);
                    }

                    if (controller.articles.isEmpty) {
                      return _buildEmptyWidget(
                          key: ValueKey('empty'), isSmallScreen: isSmallScreen);
                    }

                    // Daftar Berita
                    return AnimationLimiter(
                      key: ValueKey('list'),
                      child: RefreshIndicator(
                        onRefresh: controller.refreshNews,
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(
                              horizontal: isSmallScreen ? 10 : 16, vertical: 8),
                          itemCount: controller.articles.length,
                          itemBuilder: (context, index) {
                            final article = controller.articles[index];
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    // NewsCard sudah di-styling di permintaan sebelumnya
                                    child: NewsCard(
                                      article: article,
                                      onTap: () => Get.toNamed(
                                        Routes.NEWS_DETAIL,
                                        arguments: article,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widget Bantuan (Error, Empty, Search Dialog) ---
  // --- Semuanya sudah bergaya Glassmorphism ---

  Widget _buildErrorWidget({Key? key, bool isSmallScreen = false}) {
    return Container(
      key: key,
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 20 : 32,
          vertical: 32),
      padding: EdgeInsets.all(isSmallScreen ? 24 : 32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, 
        children: [
          Icon(Icons.cloud_off_rounded,
              size: isSmallScreen ? 60 : 80,
              color: Colors.white.withOpacity(0.9)),
          SizedBox(height: 24),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Please check your internet connection and try again.',
            style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: isSmallScreen ? 14 : 16),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32),
          ElevatedButton.icon(
            icon: Icon(Icons.refresh),
            onPressed: controller.refreshNews,
            label: Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                  horizontal: 24, vertical: isSmallScreen ? 10 : 12),
              textStyle: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget({Key? key, bool isSmallScreen = false}) {
    return Container(
      key: key,
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 20 : 32,
          vertical: 32),
      padding: EdgeInsets.all(isSmallScreen ? 24 : 32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.article_outlined,
              size: isSmallScreen ? 60 : 80, color: Colors.white.withOpacity(0.8)),
          SizedBox(height: 24),
          Text(
            'No News Found',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'We couldn\'t find any news for this category. Try selecting another one!',
            style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: isSmallScreen ? 14 : 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context, bool isSmallScreen) {
    final TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.blue.shade900.withOpacity(0.9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        title: Text('Search News', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: searchController,
          style: TextStyle(color: Colors.white), 
          decoration: InputDecoration(
            hintText: 'e.g., "Flutter"',
            hintStyle: TextStyle(color: Colors.white70),
            prefixIcon: Icon(Icons.search, color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              controller.searchNews(value);
              Navigator.of(context).pop();
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                controller.searchNews(searchController.text);
                Navigator.of(context).pop();
              }
            },
            child: Text('Search'),
          ),
        ],
      ),
    );
  }
}