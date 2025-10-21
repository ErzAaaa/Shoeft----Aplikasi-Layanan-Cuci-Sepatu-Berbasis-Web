import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aplikasites1/model/shoeService.dart';
import 'package:aplikasites1/model/shoeCleaning.dart';
import 'package:aplikasites1/model/shoeTreatment.dart';

class DetailPage extends StatefulWidget {
  final shoeService service;

  const DetailPage({super.key, required this.service});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  double _currentRating = 0.0;

  @override
  void initState() {
    super.initState();
    _loadRating();
  }

  Future<void> _loadRating() async {
    final prefs = await SharedPreferences.getInstance();
    final savedRating = prefs.getDouble('rating_${widget.service.id}') ?? 0.0;
    setState(() {
      _currentRating = savedRating;
      widget.service.rating = savedRating;
    });
  }

  Future<void> _saveRating(double rating) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('rating_${widget.service.id}', rating);
  }

  void _showRatingDialog() {
    double tempRating = _currentRating;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          backgroundColor: Colors.white,
          title: const Text(
            "RATE THIS SERVICE",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: Colors.black87,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              RatingBar.builder(
                initialRating: tempRating,
                minRating: 1,
                allowHalfRating: true,
                direction: Axis.horizontal,
                itemCount: 5,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.black87,
                ),
                onRatingUpdate: (rating) {
                  tempRating = rating;
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "CANCEL",
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                setState(() {
                  _currentRating = tempRating;
                  widget.service.rating = tempRating;
                });
                await _saveRating(tempRating);
                Navigator.pop(context);
                Navigator.pop(context, true);
              },
              child: const Text(
                "SUBMIT",
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    IconData icon = widget.service is shoeCleaning
        ? Icons.cleaning_services_outlined
        : Icons.healing_outlined;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: SizedBox(
          height: 40,
          child: Image.asset(
            'assets/image/logo.png',
            fit: BoxFit.contain,
            height: 40,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 Hero Image Section (gambar dari assets)
            Container(
              height: 400,
              width: double.infinity,
              color: Colors.grey.shade100,
              child: widget.service.imagePath.isNotEmpty
                  ? Image.asset(
                      widget.service.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Text(
                            "Gambar tidak ditemukan",
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 14),
                          ),
                        );
                      },
                    )
                  : Center(
                      child: Icon(
                        icon,
                        size: 100,
                        color: Colors.black26,
                      ),
                    ),
            ),

            const SizedBox(height: 50),

            /// Content Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.service.type.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 3,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(width: 60, height: 1, color: Colors.black26),
                  const SizedBox(height: 30),
                  Text(
                    widget.service.deskripsi,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.8,
                      color: Colors.black54,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 40),

                  /// Price
                  Row(
                    children: [
                      const Text(
                        "PRICE",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Text(
                        "Rp ${widget.service.harga.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),

                  /// Detail Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "DETAILS",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (widget.service is shoeCleaning) ...[
                          _buildDetailRow(
                            "Fabric Type",
                            (widget.service as shoeCleaning)
                                .jenisKain
                                .join(', '),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            "Fabric Color",
                            (widget.service as shoeCleaning).warnaKain,
                          ),
                        ] else if (widget.service is shoeTreatment) ...[
                          _buildDetailRow(
                            "Treatment Type",
                            (widget.service as shoeTreatment).jenisPerawatan,
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            "Duration",
                            (widget.service as shoeTreatment).durasi,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 60),

                  /// Rating Section
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          "RATING",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        RatingBarIndicator(
                          rating: _currentRating,
                          itemBuilder: (context, _) => const Icon(
                            Icons.star,
                            color: Colors.black87,
                          ),
                          itemCount: 5,
                          itemSize: 24.0,
                          direction: Axis.horizontal,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _currentRating > 0
                              ? _currentRating.toStringAsFixed(1)
                              : "Not rated yet",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: 200,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: _showRatingDialog,
                            style: OutlinedButton.styleFrom(
                              side:
                                  const BorderSide(color: Colors.black87, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(0),
                              ),
                            ),
                            child: const Text(
                              "RATE THIS SERVICE",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
