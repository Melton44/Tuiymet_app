import 'package:flutter/material.dart';

class PublicWebsitePage extends StatefulWidget {
  final VoidCallback onOpenLogin;
  final VoidCallback onOpenSignUp;

  const PublicWebsitePage({
    super.key,
    required this.onOpenLogin,
    required this.onOpenSignUp,
  });

  @override
  State<PublicWebsitePage> createState() => _PublicWebsitePageState();
}

class _PublicWebsitePageState extends State<PublicWebsitePage> {
  int _selectedNavIndex = 0; // 0: Home, 1: About Us, 2: Products, 3: Contacts

  final _contactNameController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _contactMessageController = TextEditingController();

  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color accentGreen = Color(0xFF2E7D32);

  static const List<Map<String, String>> _publicManagementNotes = [
    {
      'title': '1. Sheep Housing & Shelter Standards',
      'category': 'Housing & Biosecurity',
      'summary':
          'Ensure raised, well-ventilated slatted or dry-bedding pens with at least 1.5–2.0 m² per adult sheep, protection from rain and drafts, and separate isolation pens for newly introduced or sick animals.',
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

  static const List<Map<String, dynamic>> _productsList = [
    {
      'title': 'Breeding Rams & Ewes',
      'tag': 'Quality Livestock',
      'icon': Icons.pets,
      'description':
          'Healthy, vaccinated Dorper and Red Maasai crossbred rams and breeding ewes with documented pedigree, body condition scores, and health histories.',
      'highlight': 'Pedigree & Vet Verified',
    },
    {
      'title': 'Slaughter & Market Sheep',
      'tag': 'Farm-Direct Meat',
      'icon': Icons.storefront_outlined,
      'description':
          'Well-finished rams and wethers raised on balanced pasture and mineral supplementation, available for individual buyers, butcheries, and events.',
      'highlight': 'Bulk & Single Orders',
    },
    {
      'title': 'Formulated Sheep Feeds & Mineral Licks',
      'tag': 'Nutrition & Fodder',
      'icon': Icons.grass,
      'description':
          'Baled Rhodes grass hay, Lucerne pellets, dairy-grade sheep concentrates, and high-phosphorus mineral blocks tailored to your flock’s DMI needs.',
      'highlight': 'Boosts Daily Weight Gain',
    },
    {
      'title': 'Organic Sheep Manure',
      'tag': 'Soil Enrichment',
      'icon': Icons.compost,
      'description':
          'Composted, nutrient-rich sheep manure ideal for vegetable farming, pasture rejuvenation, and climate-resilient crop production.',
      'highlight': 'Available in 50kg Bags',
    },
    {
      'title': 'Veterinary & Advisory Services',
      'tag': 'Herd Health',
      'icon': Icons.medical_services_outlined,
      'description':
          'On-farm vaccination drives, scheduled deworming, pregnancy diagnosis, and nutrition consultations led by Tuiymet’s veterinary team.',
      'highlight': 'Member & Farmer Support',
    },
    {
      'title': 'Cooperative Membership & Training',
      'tag': 'Farmer Empowerment',
      'icon': Icons.groups_outlined,
      'description':
          'Access digital flock tracking, breeding alerts, group savings, and hands-on workshops on modern climate-smart sheep husbandry.',
      'highlight': 'Join via Sign Up',
    },
  ];

  @override
  void dispose() {
    _contactNameController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _contactMessageController.dispose();
    super.dispose();
  }

  void _submitContactForm() {
    final name = _contactNameController.text.trim();
    final message = _contactMessageController.text.trim();
    if (name.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name and message before sending.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    _contactNameController.clear();
    _contactEmailController.clear();
    _contactPhoneController.clear();
    _contactMessageController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Thank you, $name! Your inquiry has been received by Tuiymet Ecofarmers Group.'),
        backgroundColor: primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= 850;

    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND PHOTO (Uploaded Sunset Sheep Image)
          Positioned.fill(
            child: Image.asset(
              'assets/website_bg.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/sheep.jpeg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Soft gradient scrim so cards and navigation stay legible
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.32),
                    Colors.black.withValues(alpha: 0.22),
                    Colors.black.withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
          ),

          // FOREGROUND CONTENT
          SafeArea(
            child: Column(
              children: [
                // TOP NAVIGATION BAR
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.fromLTRB(
                    isWide ? 32 : 12,
                    12,
                    isWide ? 32 : 12,
                    0,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 24 : 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      // Brand Logo + Title
                      InkWell(
                        onTap: () => setState(() => _selectedNavIndex = 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                'assets/logo.jpeg',
                                height: 40,
                                width: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: primaryGreen.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.eco,
                                      color: primaryGreen, size: 24),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Flexible(
                              child: Text(
                                'Tuiymet Ecofarmers',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Navigation Links: Home | About Us | Products | Contacts
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          _navLink('Home', 0),
                          _navLink('About Us', 1),
                          _navLink('Products', 2),
                          _navLink('Contacts', 3),
                        ],
                      ),

                      // Auth Actions: Log In & Sign Up
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryGreen,
                              side: const BorderSide(color: primaryGreen),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: widget.onOpenLogin,
                            child: const Text(
                              'Log In',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: widget.onOpenSignUp,
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ACTIVE PAGE CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 32 : 14,
                            vertical: 22,
                          ),
                          child: Column(
                            children: [
                              if (_selectedNavIndex == 0)
                                _buildHomeSection(isWide),
                              if (_selectedNavIndex == 1)
                                _buildAboutUsSection(isWide),
                              if (_selectedNavIndex == 2)
                                _buildProductsSection(isWide),
                              if (_selectedNavIndex == 3)
                                _buildContactsSection(isWide),
                              const SizedBox(height: 28),
                              _buildFooter(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navLink(String label, int index) {
    final bool isActive = _selectedNavIndex == index;
    return TextButton(
      onPressed: () => setState(() => _selectedNavIndex = index),
      style: TextButton.styleFrom(
        backgroundColor: isActive
            ? primaryGreen.withValues(alpha: 0.12)
            : Colors.transparent,
        foregroundColor: isActive ? primaryGreen : Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  // ==================== 1. HOME PAGE SECTION ====================
  Widget _buildHomeSection(bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Card
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 36 : 22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Ecofarming for a Climate-Resilient Future',
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Better Care. Greater Yields.',
                style: TextStyle(
                  fontSize: isWide ? 36 : 24,
                  fontWeight: FontWeight.w900,
                  color: primaryGreen,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tuiymet Ecofarmers Group unites sheep farmers through modern husbandry, veterinary care, precision feed planning, and transparent cooperative management.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: widget.onOpenSignUp,
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: const Text('Join as a Member',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryGreen,
                      side: const BorderSide(color: primaryGreen),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => setState(() => _selectedNavIndex = 2),
                    icon: const Icon(Icons.storefront_outlined, size: 18),
                    label: const Text('Explore Products',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Quick Highlights
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isWide ? 3 : 1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isWide ? 1.65 : 2.5,
          children: [
            _buildGlassCard(
              icon: Icons.pets,
              title: 'Flock & Breeding Registry',
              description:
                  'Track ear tags, ewe/ram mating schedules, and automated 5-month lambing alerts.',
            ),
            _buildGlassCard(
              icon: Icons.medical_services_outlined,
              title: 'Veterinary & Health Logs',
              description:
                  'Scheduled vet visits, vaccination tracking, clinical treatment logs, and withdrawal alerts.',
            ),
            _buildGlassCard(
              icon: Icons.calculate_outlined,
              title: 'Precision DMI Nutrition',
              description:
                  'Weight-based Dry Matter Intake (DMI) calculator and locally sourced feed rations.',
            ),
          ],
        ),

        const SizedBox(height: 26),

        // Public Management Notes Section
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 28 : 18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.menu_book_rounded, color: primaryGreen, size: 26),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Sheep Management Notes & Best Practices',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Public husbandry guidelines prepared for Tuiymet Ecofarmers members and visitors.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              ..._publicManagementNotes.map((note) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6FAF6),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: primaryGreen.withValues(alpha: 0.18)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Text(
                            note['title']!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryGreen,
                            ),
                          ),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor:
                                primaryGreen.withValues(alpha: 0.10),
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
                          fontSize: 13.5,
                          color: Colors.black87,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== 2. ABOUT US SECTION ====================
  Widget _buildAboutUsSection(bool isWide) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 32 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About Tuiymet Ecofarmers Group',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tuiymet Ecofarmers Group is a community-driven sheep farming cooperative dedicated to improving flock productivity, animal welfare, and farmer incomes through climate-smart livestock practices.',
            style:
                TextStyle(fontSize: 15, color: Colors.black87, height: 1.55),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isWide ? 2 : 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isWide ? 2.2 : 2.4,
            children: [
              _buildAboutPillar(
                icon: Icons.flag_outlined,
                title: 'Our Mission',
                body:
                    'To equip smallholder and commercial sheep farmers with shared veterinary access, structured breeding data, quality feeds, and collective market power.',
              ),
              _buildAboutPillar(
                icon: Icons.visibility_outlined,
                title: 'Our Vision',
                body:
                    'A resilient, profitable, and sustainable sheep-farming ecosystem where every member achieves healthy flocks and consistent yields.',
              ),
              _buildAboutPillar(
                icon: Icons.verified_user_outlined,
                title: 'Transparent Governance',
                body:
                    'Managed by elected officials—Chairperson, Secretary, Treasurer, and Group Veterinarian—with Admin-verified member onboarding.',
              ),
              _buildAboutPillar(
                icon: Icons.eco_outlined,
                title: 'Climate-Resilient Practices',
                body:
                    'Promoting rotational grazing, pasture conservation, organic manure recycling, and disease-resistant breeding stock.',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: primaryGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.how_to_reg, color: primaryGreen, size: 30),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Want to become a registered member? Sign up using the button at the top—once verified by our Admin or Secretary, you will gain full access to the Members Portal.',
                    style: TextStyle(fontSize: 13.5, color: Colors.black87),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: widget.onOpenSignUp,
                  child: const Text('Sign Up'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutPillar({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAF6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: primaryGreen.withValues(alpha: 0.12),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                      fontSize: 13, color: Colors.black87, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 3. PRODUCTS SECTION ====================
  Widget _buildProductsSection(bool isWide) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 32 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Group Products & Farm Services',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Quality sheep stock, feeds, organic inputs, and veterinary support supplied by Tuiymet Ecofarmers.',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _productsList.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 3 : 1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isWide ? 1.15 : 1.75,
            ),
            itemBuilder: (context, index) {
              final product = _productsList[index];
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6FAF6),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      Border.all(color: primaryGreen.withValues(alpha: 0.18)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  primaryGreen.withValues(alpha: 0.12),
                              child: Icon(product['icon'] as IconData,
                                  color: primaryGreen),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: accentGreen.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                product['tag'] as String,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          product['title'] as String,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product['description'] as String,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product['highlight'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedNavIndex = 3),
                          child: const Text('Inquire →',
                              style: TextStyle(
                                  color: primaryGreen,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==================== 4. CONTACTS SECTION ====================
  Widget _buildContactsSection(bool isWide) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 32 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contact Tuiymet Ecofarmers Group',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Reach out for livestock orders, veterinary consultations, feed supply, or cooperative membership.',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          Flex(
            direction: isWide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Contact Details Column
              Expanded(
                flex: isWide ? 4 : 0,
                child: Column(
                  children: [
                    _buildContactTile(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                      subtitle: 'Nakuru County, Kenya',
                    ),
                    const SizedBox(height: 12),
                    _buildContactTile(
                      icon: Icons.email_outlined,
                      title: 'Email Address',
                      subtitle: 'info@tuiymet.co.ke',
                    ),
                    const SizedBox(height: 12),
                    _buildContactTile(
                      icon: Icons.phone_outlined,
                      title: 'Phone & WhatsApp',
                      subtitle: '+254 700 000 000 (Mon – Sat, 8:00 AM – 5:00 PM)',
                    ),
                    const SizedBox(height: 12),
                    _buildContactTile(
                      icon: Icons.language,
                      title: 'Web Portal',
                      subtitle: 'https://tuiymet.co.ke',
                    ),
                  ],
                ),
              ),
              SizedBox(width: isWide ? 24 : 0, height: 20),

              // Inquiry Form Column
              Expanded(
                flex: isWide ? 5 : 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6FAF6),
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: primaryGreen.withValues(alpha: 0.18)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Send Us a Message',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _contactNameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _contactEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _contactPhoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _contactMessageController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'How can we help you? *',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _submitContactForm,
                          icon: const Icon(Icons.send, size: 18),
                          label: const Text('Submit Inquiry',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: primaryGreen.withValues(alpha: 0.12),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: primaryGreen)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 13, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: primaryGreen.withValues(alpha: 0.12),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          const Text(
            '© 2026 Tuiymet Ecofarmers Group. All rights reserved.',
            style: TextStyle(fontSize: 12.5, color: Colors.black87),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: widget.onOpenLogin,
                child: const Text('Member Log In',
                    style: TextStyle(
                        color: primaryGreen, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                ),
                onPressed: widget.onOpenSignUp,
                child: const Text('Sign Up'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}