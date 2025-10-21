import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aplikasites1/model/shoeService.dart';
import 'package:aplikasites1/model/shoeTreatment.dart';
import 'package:aplikasites1/model/shoeCleaning.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  final String username;

  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<shoeService> _filteredServices = [];
  String _activeSection = "HOME";

  // 🔹 Daftar layanan
  final List<shoeService> _services = [
    shoeCleaning(
      id: 1,
      type: "Fast Clean",
      deskripsi: "Membersihkan sepatu Anda secara cepat tanpa menunggu lama.",
      harga: 35000,
      jenisKain: ["Canvas", "Suede"],
      imagePath: "assets/image/fast_clean.jpg",
      warnaKain: "Putih",
    ),
    shoeTreatment(
      id: 2,
      type: "Leather Treatment",
      deskripsi: "Perawatan sepatu kulit agar tetap lembut dan awet.",
      harga: 75000,
      jenisPerawatan: "Kulit",
      durasi: "3 hari",
      imagePath: "assets/image/leather_treatment.jpg",
    ),
    shoeCleaning(
      id: 3,
      type: "Sport Clean",
      deskripsi: "Pembersihan menyeluruh untuk sepatu olahraga.",
      harga: 60000,
      jenisKain: ["Mesh", "Karet"],
      imagePath: "assets/image/sport_clean.jpg",
      warnaKain: "Hitam",
    ),
    shoeTreatment(
      id: 4,
      type: "Suede Treatment",
      deskripsi: "Perawatan sepatu suede agar tetap lembut dan tidak kusam.",
      harga: 80000,
      jenisPerawatan: "Suede",
      durasi: "4 hari",
      imagePath: "assets/image/suede_treatment.jpg",
    ),
  ];

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _filteredServices = List.from(_services);
    _loadRatings();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  // 🔹 Ambil rating tersimpan
  Future<void> _loadRatings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (var service in _services) {
        service.rating = prefs.getDouble('rating_${service.id}') ?? 0.0;
      }
    });
  }

  // 🔹 Navigasi section
  void _scrollToSection(String section) {
    setState(() => _activeSection = section);

    final double position = switch (section) {
      "HOME" => 0,
      "SERVICES" => 950,
      "ABOUT US" => 1800,
      _ => 0,
    };

    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  // 🔹 Filter layanan
  void _filterServices(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredServices = List.from(_services);
      } else {
        _filteredServices = _services.where((service) {
          final q = query.toLowerCase();
          return service.type.toLowerCase().contains(q) ||
              service.deskripsi.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  // 🔹 Konfirmasi logout
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah Anda yakin ingin logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  // 🔹 UI utama
  @override
  Widget build(BuildContext context) {
    final displayName = widget.username.isNotEmpty ? widget.username : "User";

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildBanner(displayName),
                const SizedBox(height: 80),
                _buildFeatureSection(),
                const SizedBox(height: 100),
                _buildSearchBar(),
                const SizedBox(height: 60),
                _buildServiceTitle(),
                const SizedBox(height: 50),
                _buildServiceGrid(),
                const SizedBox(height: 100),
                _buildAboutUsSection(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 AppBar
  Widget _buildAppBar(BuildContext context) => SliverAppBar(
        expandedHeight: 0,
        floating: true,
        pinned: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Image.asset('assets/image/logo.png', fit: BoxFit.contain),
        ),
        leadingWidth: 100,
        actions: [
          _buildNavButton("HOME"),
          _buildNavButton("SERVICES"),
          _buildNavButton("ABOUT US"),
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.black87),
            onPressed: () => _confirmLogout(context),
          ),
          const SizedBox(width: 10),
        ],
      );

  // 🔹 Tombol navigasi
  Widget _buildNavButton(String label) {
    final isActive = _activeSection == label;
    return TextButton(
      onPressed: () => _scrollToSection(label),
      style: TextButton.styleFrom(
        foregroundColor: isActive ? Colors.orange : Colors.black87,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.orange : Colors.black87,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 12,
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 2,
              width: 18,
              color: Colors.orange,
            ),
        ],
      ),
    );
  }

  // 🔹 Banner
  Widget _buildBanner(String displayName) => FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          children: [
            SizedBox(
              height: 600,
              width: double.infinity,
              child: Image.asset('assets/image/banner.png', fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
            Positioned.fill(
              top: 120,
              child: Align(
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    Text(
                      'Halo, $displayName!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Selamat datang di layanan ShoeCarePro',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 200),
                    ElevatedButton(
                      onPressed: () => _scrollToSection("SERVICES"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      child: const Text("Get Started", style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  // 🔹 Fitur
  Widget _buildFeatureSection() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildFeature(
                Icons.cleaning_services_outlined,
                'PROFESSIONAL CLEANING',
                'Sepatu dibersihkan dengan teknik dan alat profesional untuk hasil maksimal.',
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              child: _buildFeature(
                Icons.healing_outlined,
                'PREMIUM TREATMENT',
                'Gunakan perawatan bahan berkualitas agar sepatu tetap awet dan berkilau.',
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              child: _buildFeature(
                Icons.local_shipping_outlined,
                'FAST SERVICE',
                'Layanan cepat dan efisien dengan hasil bersih seperti baru.',
              ),
            ),
          ],
        ),
      );

  Widget _buildFeature(IconData icon, String title, String description) => Column(
        children: [
          Icon(icon, size: 40, color: Colors.black87),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      );

  // 🔹 Search bar
  Widget _buildSearchBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: SizedBox(
          width: 500,
          child: TextField(
            controller: _searchController,
            onChanged: _filterServices,
            decoration: InputDecoration(
              hintText: "Cari layanan...",
              prefixIcon: const Icon(Icons.search, color: Colors.black38),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
      );

  // 🔹 Judul & Grid layanan
  Widget _buildServiceTitle() => const Text(
        'OUR SERVICES',
        style:
            TextStyle(fontSize: 24, letterSpacing: 3, fontWeight: FontWeight.w300),
      );

  Widget _buildServiceGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double maxItemWidth = width < 600 ? 280 : 350;
        double aspectRatio = width < 600 ? 0.95 : 1.1;

        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1000),
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: maxItemWidth,
                childAspectRatio: aspectRatio,
                crossAxisSpacing: 25,
                mainAxisSpacing: 25,
              ),
              itemCount: _filteredServices.length,
              itemBuilder: (context, index) {
                final service = _filteredServices[index];
                return GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(service: service),
                      ),
                    );
                    if (result == true) await _loadRatings();
                  },
                  child: _buildServiceCard(service),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceCard(shoeService service) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Image.asset(
                service.imagePath,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Text(
                    "Gambar tidak ditemukan",
                    style: TextStyle(fontSize: 11, color: Colors.redAccent),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.type.toUpperCase(),
                      style:
                          const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.deskripsi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: service.rating,
                          itemBuilder: (context, _) =>
                              const Icon(Icons.star, color: Colors.black87),
                          itemCount: 5,
                          itemSize: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          service.rating > 0
                              ? service.rating.toStringAsFixed(1)
                              : "0.0",
                          style:
                              const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  // 🔹 About Us
  Widget _buildAboutUsSection(BuildContext context) => Container(
        color: Colors.grey.shade100,
        padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "ABOUT US",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w400,
                letterSpacing: 3,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Kami adalah tim profesional yang berfokus pada layanan perawatan sepatu dan fashion care. "
              "Dengan pengalaman dan teknologi pembersihan modern, kami memastikan sepatu Anda kembali bersih, wangi, dan nyaman dipakai. "
              "Kepuasan pelanggan adalah prioritas utama kami.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.7),
            ),
            const SizedBox(height: 40),
            const Text(
              "📍 Lokasi Kami",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Jl. Krido, Maospati, Magetan, Jawa Timur",
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 30),
            const Text(
              "📞 Hubungi Kami",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Membuka WhatsApp ke +62 812-3456-7890..."),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                "+62 812-3456-7890 (WhatsApp)",
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Email: support@shoecarepro.id",
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 50),
            const Divider(thickness: 0.3, color: Colors.black26),
            const SizedBox(height: 10),
            const Text(
              "© 2025 ShoeCarePro - All Rights Reserved",
              style: TextStyle(fontSize: 11, color: Colors.black38),
            ),
          ],
        ),
      );
}
