import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:news_app/models/news_article.dart';
import 'package:news_app/utils/app_colors.dart';

class NewsDetailView extends StatefulWidget {
  @override
  _NewsDetailViewState createState() => _NewsDetailViewState();
}

class _NewsDetailViewState extends State<NewsDetailView>
    with SingleTickerProviderStateMixin {
  late final NewsArticle article;
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    article = Get.arguments as NewsArticle;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(begin: Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Samakan dengan HomeView
      extendBodyBehindAppBar: true, // Samakan dengan HomeView
      body: Container(
        // Tambahkan gradien di seluruh body
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.8),
              Colors.purple.shade400
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 320,
              pinned: true,
              stretch: true,
              elevation: 0, // Samakan dengan HomeView
              backgroundColor: Colors.transparent, // Samakan dengan HomeView
              
              // Pastikan ikon (termasuk tombol back) berwarna putih
              iconTheme: IconThemeData(color: Colors.white), 
              actionsIconTheme: IconThemeData(color: Colors.white),

              // Judul yang muncul saat di-scroll
              title: Text(
                article.source?.name ?? '',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white, // Pastikan warna putih
                  shadows: [ // Tambahkan bayangan
                    Shadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              centerTitle: true,

              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gambar
                    article.urlToImage != null
                        ? CachedNetworkImage(
                            imageUrl: article.urlToImage!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppColors.divider.withOpacity(0.1),
                              child: Center(child: CircularProgressIndicator(color: Colors.white)),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.divider.withOpacity(0.1),
                              child: Icon(
                                Icons.image_not_supported,
                                size: 50,
                                color: Colors.white.withOpacity(0.5),
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.divider.withOpacity(0.1),
                            child: Icon(
                              Icons.newspaper,
                              size: 50,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                    // Gradient Overlay (Sudah cocok dengan tema gelap)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                          ],
                          stops: [0.0, 0.4, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.share), // Ikon sudah putih dari actionsIconTheme
                  onPressed: () => _shareArticle(),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'copy_link':
                        _copyLink();
                        break;
                      case 'open_browser':
                        _openInBrowser();
                        break;
                    }
                  },
                  // PopupMenuButton akan otomatis menggunakan tema terang
                  // jadi biarkan ikon di dalam menu berwarna gelap
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'copy_link',
                      child: Row(
                        children: [
                          Icon(Icons.copy, color: AppColors.textSecondary),
                          SizedBox(width: 12),
                          Text('Copy Link'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'open_browser',
                      child: Row(
                        children: [
                          Icon(Icons.open_in_browser,
                              color: AppColors.textSecondary),
                          SizedBox(width: 12),
                          Text('Open in Browser'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: Offset(0, -24), 
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    // --- Konten "Sheet" bergaya Glassmorphism ---
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2), // Gaya Glass
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        border: Border.all(color: Colors.white.withOpacity(0.3)), // Border Glass
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: Offset(0, -5),
                          )
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 24, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Source and Date
                            Row(
                              children: [
                                if (article.source?.name != null) ...[
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      // Ubah background tag
                                      color: Colors.white.withOpacity(0.3), 
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      article.source!.name!,
                                      style: TextStyle(
                                        color: Colors.white, // Ubah teks jadi putih
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                ],
                                if (article.publishedAt != null) ...[
                                  Expanded(
                                    child: Text(
                                      timeago.format(
                                          DateTime.parse(article.publishedAt!)),
                                      style: TextStyle(
                                        // Ubah teks jadi putih transparan
                                        color: Colors.white.withOpacity(0.7), 
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            SizedBox(height: 16),

                            // Title
                            if (article.title != null) ...[
                              Text(
                                article.title!,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white, // Ubah teks jadi putih
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 16),
                            ],

                            // Description
                            if (article.description != null) ...[
                              Text(
                                article.description!,
                                style: TextStyle(
                                  fontSize: 17,
                                  // Ubah teks jadi putih transparan
                                  color: Colors.white.withOpacity(0.85), 
                                  height: 1.6,
                                ),
                              ),
                              SizedBox(height: 20),
                              Divider(color: Colors.white.withOpacity(0.3)), // Ubah warna divider
                              SizedBox(height: 20),
                            ],

                            // Content
                            if (article.content != null) ...[
                              Text(
                                'Story Details',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white, // Ubah teks jadi putih
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                article.content!,
                                style: TextStyle(
                                  fontSize: 17,
                                  // Ubah teks jadi putih transparan
                                  color: Colors.white.withOpacity(0.85),
                                  height: 1.6,
                                ),
                              ),
                              SizedBox(height: 32),
                            ],

                            // Read More Button
                            if (article.url != null) ...[
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: Icon(Icons.open_in_new, size: 20),
                                  onPressed: _openInBrowser,
                                  style: ElevatedButton.styleFrom(
                                    // Samakan dengan tombol Search di HomeView
                                    backgroundColor: Colors.orangeAccent, 
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 18),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    textStyle: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  label: Text('Read Full Article'),
                                ),
                              ),
                            ],
                            SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper methods (Update Snackbar UI) ---

  void _shareArticle() {
    if (article.url != null) {
      Share.share(
        '${article.title ?? 'Check out this news'}\n\n${article.url!}',
        subject: article.title,
      );
    }
  }

  void _copyLink() {
    if (article.url != null) {
      Clipboard.setData(ClipboardData(text: article.url!));
      Get.snackbar(
        'Success',
        'Link copied to clipboard',
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 2),
        // Style Snackbar (Success)
        backgroundColor: Colors.green.shade600.withOpacity(0.9),
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
        borderRadius: 12,
        borderWidth: 1,
        borderColor: Colors.white.withOpacity(0.3),
      );
    }
  }

  void _openInBrowser() async {
    if (article.url != null) {
      final Uri url = Uri.parse(article.url!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          'Error',
          'Could not open the link',
          snackPosition: SnackPosition.BOTTOM,
          // Style Snackbar (Error)
          backgroundColor: Colors.red.shade800.withOpacity(0.9),
          colorText: Colors.white,
          margin: EdgeInsets.all(12),
          borderRadius: 12,
          borderWidth: 1,
          borderColor: Colors.white.withOpacity(0.3),
        );
      }
    }
  }
}