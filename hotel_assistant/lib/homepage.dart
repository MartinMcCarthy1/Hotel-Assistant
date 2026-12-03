
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color darkBlue = Color(0xFF263B53);
  static const Color lightCream = Color(0xFFFFF4EE);
  static const Color cardBlue = Color(0xFFD7DCE8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color bodyText = Color(0xFF465568);
  static const Color mutedText = Color(0xFF536174);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isDesktop = screenWidth >= 800;

        final horizontalPadding = screenWidth >= 800
            ? 48.0
            : screenWidth >= 600
                ? 32.0
                : 20.0;

        return Container(
          color: lightCream,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome image with transparent overlay
                  Container(
                    height: isDesktop ? 170 : 150,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1400&q=85',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      color: const Color.fromRGBO(0, 0, 0, 0.45),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'WELCOME TO',
                              style: TextStyle(
                                color: white,
                                fontSize: isDesktop ? 18 : 15,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'OCEANSIDE',
                              style: TextStyle(
                                color: white,
                                fontSize: isDesktop ? 54 : 38,
                                fontWeight: FontWeight.bold,
                                letterSpacing: isDesktop ? 8 : 5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Hotel introduction
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: isDesktop ? 48 : 32,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'A Piece of Paradise',
                              style: TextStyle(
                                color: darkBlue,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Welcome to Oceanside, your little escape to paradise. '
                              'Located along the beautiful shores of Opal Bay, '
                              'our hotel is the perfect place to relax, unwind and '
                              'enjoy the island life. Whether you are spending the day '
                              'by the pool or exploring the local scenery, '
                              'there is something for everyone.',
                              style: TextStyle(
                                color: bodyText,
                                fontSize: 14,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Attractions section
                            const Text(
                              'Discover Opal Bay',
                              style: TextStyle(
                                color: darkBlue,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Make the most of your time:',
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Attractions display in columns on desktop
                            if (isDesktop)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _attractionCard(
                                      icon: Icons.beach_access,
                                      title: 'Whitesand Beach',
                                      description:
                                          'Relax on soft white sand and enjoy the clear '
                                          'turquoise waters.',
                                      isDesktop: true,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _attractionCard(
                                      icon: Icons.water,
                                      title: 'Opal Falls',
                                      description:
                                          'Discover a beautiful tropical waterfall '
                                          'surrounded by lush greenery.',
                                      isDesktop: true,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _attractionCard(
                                      icon: Icons.scuba_diving,
                                      title: 'Coral Reef',
                                      description:
                                          'Explore colourful marine life and enjoy '
                                          'a day of snorkelling.',
                                      isDesktop: true,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  _attractionCard(
                                    icon: Icons.beach_access,
                                    title: 'Whitesand Beach',
                                    description:
                                        'Relax on soft white sand and enjoy the clear '
                                        'turquoise waters.',
                                  ),
                                  _attractionCard(
                                    icon: Icons.water,
                                    title: 'Opal Falls',
                                    description:
                                        'Discover a beautiful tropical waterfall '
                                        'surrounded by lush greenery.',
                                  ),
                                  _attractionCard(
                                    icon: Icons.scuba_diving,
                                    title: 'Coral Reef',
                                    description:
                                        'Explore colourful marine life and enjoy '
                                        'a day of snorkelling.',
                                  ),
                                ],
                              ),

                            const SizedBox(height: 20),

                            // Concierge information
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: const Color(0xFFC3CAD8),
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Need a little help?',
                                    style: TextStyle(
                                      color: darkBlue,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Our concierge is here to help with '
                                    'recommendations, hotel information and '
                                    'anything you need during your stay.',
                                    style: TextStyle(
                                      color: bodyText,
                                      fontSize: 14,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _attractionCard({
    required IconData icon,
    required String title,
    required String description,
    bool isDesktop = false,
  }) {
    return SizedBox(
      height: isDesktop ? 140 : null,
      child: Card(
        color: cardBlue,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
          side: const BorderSide(color: Color(0xFFC3CAD8)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, color: darkBlue, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: darkBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: bodyText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
