import 'package:flutter/material.dart';

class PublicWebsitePage extends StatelessWidget {
  final VoidCallback onOpenLogin;
  final VoidCallback onOpenSignUp;

  const PublicWebsitePage({
    super.key,
    required this.onOpenLogin,
    required this.onOpenSignUp,
  });

  static const List<Map<String, String>> _publicManagementNotes = [
    {
      'title': '1. Sheep Housing & Shelter Standards',
      'category': 'Housing & Biosecurity',
      'summary':
          'Ensure raised, well-ventilated slatted or dry-bedding pens with at least 1.5–2.0 m² per adult sheep, protection from rain/drafts, and separate isolation pens for newly introduced or sick animals.',
    },
    {
      'title': '2. Newborn Lamb Care (First 48 Hours)',
      'category': 'Lambing Management',
      'summary':
          'Dip the navel cord in 7% tincture of iodine immediately after birth, ensure colostrum intake within the first 1–2 hours (10% of birth weight), and keep lambs warm and dry.',
    },
    {
      'title': '3. Deworming & Vaccination Protocol',
      'category': 'Disease Prevention',
      'summary':
          'Deworm every 3 months (and before/after rainy seasons) using rotating anthelmintics. Vaccinate annually against Enterotoxaemia (Pulpy Kidney), PPR, and Foot-and-Mouth disease.',
    },
    {
      'title': '4. Daily Dry Matter Intake (DMI) & Feeding',
      'category': 'Nutrition & Feeds',
      'summary':
          'Feed 3%–4% of body weight in dry matter daily using quality Napier grass, Rhodes hay, or Lucerne, supplemented with mineral licks and clean ad-libitum water.',
    },
    {
      'title': '5. Breeding & Ram Selection Guidelines',
      'category': 'Flock Genetics',
      'summary':
          'Maintain a 1:25–1:30 ram-to-ewe ratio, rotate breeding rams every 18–24 months to prevent inbreeding, and track the 5-month (147–152 day) gestation window for pre-lambing steaming up.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF1B5E20);
    const Color accentGreen = Color(0xFF2E7D32);
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: Column(
        children: [
          // TOP WEBSITE NAVBAR (Sign Up & Log In at the top)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48 : 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.eco, color: primaryGreen, size: 26),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Tuiymet Ecofarmers Group',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryGreen,
                    side: const BorderSide(color: primaryGreen),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: onOpenLogin,
                  child: const Text(
                    'Log In',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: onOpenSignUp,
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // SCROLLABLE WEBSITE BODY
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 32 : 16,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HERO BANNER
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(isWide ? 40 : 24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              colors: [primaryGreen, accentGreen],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withValues(alpha: 0.25),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Sustainable Sheep Farming Cooperative',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Empowering Farmers Through Modern Sheep Husbandry & Cooperative Growth',
                                style: TextStyle(
                                  fontSize: isWide ? 32 : 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Tuiymet Ecofarmers Group brings together dedicated sheep farmers to share veterinary best practices, precision nutrition planning, pedigree breeding records, and transparent cooperative management.',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white70,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: primaryGreen,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                    onPressed: onOpenSignUp,
                                    icon: const Icon(Icons.person_add_alt_1),
                                    label: const Text(
                                      'Join Tuiymet Ecofarmers',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side:
                                          const BorderSide(color: Colors.white),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                    onPressed: onOpenLogin,
                                    icon: const Icon(Icons.login),
                                    label: const Text(
                                      'Member Portal Login',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ABOUT THE GROUP SECTION
                        const Text(
                          'About Tuiymet Ecofarmers Group',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'What our cooperative provides to registered farmers once approved by the Admin or Secretary:',
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 16),

                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: isWide ? 3 : 1,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: isWide ? 1.55 : 2.3,
                          children: [
                            _buildInfoCard(
                              icon: Icons.pets,
                              title: 'Flock & Breeding Registry',
                              description:
                                  'Digital ear-tag tracking, ewe/ram pedigree records, and automated 5-month lambing alerts.',
                            ),
                            _buildInfoCard(
                              icon: Icons.medical_services_outlined,
                              title: 'Veterinary & Health Logs',
                              description:
                                  'Scheduled vet appointments, clinical treatment records, withdrawal tracking, and herd health advisories.',
                            ),
                            _buildInfoCard(
                              icon: Icons.calculate_outlined,
                              title: 'Precision DMI Nutrition',
                              description:
                                  'Weight-based Dry Matter Intake (DMI) calculator and locally available fodder & concentrate guides.',
                            ),
                          ],
                        ),

                        const SizedBox(height: 36),

                        // MANAGEMENT NOTES SECTION (Publicly readable)
                        Row(
                          children: [
                            const Icon(Icons.menu_book_rounded,
                                color: primaryGreen, size: 26),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Sheep Management Notes & Best Practices',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Open husbandry guidelines curated for Tuiymet Ecofarmers members and visitors.',
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 16),

                        ..._publicManagementNotes.map((note) {
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: primaryGreen.withValues(alpha: 0.15)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        note['title']!,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: primaryGreen,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      visualDensity: VisualDensity.compact,
                                      backgroundColor:
                                          primaryGreen.withValues(alpha: 0.1),
                                      label: Text(
                                        note['category']!,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  note['summary']!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 24),

                        // FOOTER / MEMBERSHIP APPROVAL NOTE
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: primaryGreen.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Ready to access the Members Portal?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Create an account using the Sign Up button above. Once approved by the Admin or Secretary, you will have full access to the Members Page and your assigned group tools.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 13, color: Colors.black87),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryGreen,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: onOpenSignUp,
                                child: const Text('Sign Up Now'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    const Color primaryGreen = Color(0xFF1B5E20);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: primaryGreen.withValues(alpha: 0.12),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}