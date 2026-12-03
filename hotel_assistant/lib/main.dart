
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'homepage.dart';
import 'bookingpage.dart';
import 'hotelshop.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const HotelAssistantApp());
}

class HotelAssistantApp extends StatelessWidget {
  const HotelAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oceanside Resort Hotel Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF263B53)),
        scaffoldBackgroundColor: const Color(0xFFFFF4EE),
        useMaterial3: true,
      ),
      home: const HotelHomePage(),
    );
  }
}

class HotelHomePage extends StatefulWidget {
  const HotelHomePage({super.key});

  @override
  State<HotelHomePage> createState() => _HotelHomePageState();
}

class _HotelHomePageState extends State<HotelHomePage> {
  final TextEditingController _controller = TextEditingController();

  final List<ChatMessage> _messages = [
    const ChatMessage(
      'Welcome! I am your hotel assistant. Ask about check-in, Wi-Fi, breakfast, or hotel services.',
      false,
    ),
  ];

  int _selectedIndex = 0;

  static const Color darkBlue = Color(0xFF263B53);
  static const Color lightCream = Color(0xFFFFF4EE);
  static const Color cardBlue = Color(0xFFD7DCE8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color mutedText = Color(0xFF536174);

  String _reply(String question) {
    final q = question.toLowerCase();

    if (q.contains('check-in') || q.contains('check in')) {
      return 'Check-in time: 3:00 PM. Please confirm with reception.';
    }

    if (q.contains('check-out') || q.contains('check out')) {
      return 'Check-out time: 11:00 AM. Please confirm with reception.';
    }

    if (q.contains('wifi') || q.contains('wi-fi')) {
      return 'Ask reception for the current Wi-Fi network and password.';
    }

    if (q.contains('beach')) {
      return 'Whitesand Beach is one of the local attractions at Opal Bay. Ask reception for directions and information about beach facilities.';
    }

    if (q.contains('attraction') ||
        q.contains('things to do') ||
        q.contains('activities') ||
        q.contains('places to visit')) {
      return 'There are some lovely places to explore around Opal Bay, including Whitesand Beach, Opal Falls and Coral Reef.';
    }

    if (q.contains('towel') ||
        q.contains('housekeeping') ||
        q.contains('room service')) {
      return 'Please contact reception for assistance with towels, housekeeping or room service requests. We are happy to help you with your needs.';
    }

    if (q.contains('parking')) {
      return 'Main parking is located at the front of the hotel. Additional parking is available at the rear of the property. Please contact reception for more information.';
    }

    if (q.contains('breakfast') || q.contains('food')) {
      return 'Breakfast is served from 7:00 AM to 10:00 AM in the hotel restaurant. Please contact reception for more information.';
    }

    return 'I can help with check-in, check-out, Wi-Fi, beach access, local attractions and hotel services. For other questions, please contact reception.';
  }

  void _send([String? suggested]) {
    final text = (suggested ?? _controller.text).trim();

    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text, true));
      _messages.add(ChatMessage(_reply(text), false));
    });

    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildCurrentPage() {
    if (_selectedIndex == 0) {
      return const HomePage();
    } else if (_selectedIndex == 1) {
      return const BookingPage();
    } else if (_selectedIndex == 2) {
      return _buildConcierge();
    } else {
      return const ShopPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          backgroundColor: lightCream,
          body: isDesktop
              ? Row(
                  children: [
                    _buildDesktopNavigation(),
                    Expanded(child: _buildCurrentPage()),
                  ],
                )
              : _buildCurrentPage(),

          // Bottom navigation on mobile and tablet
          bottomNavigationBar: isDesktop
              ? null
              : SafeArea(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: darkBlue,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _navigationOption(
                            index: 0,
                            label: 'Home',
                            icon: Icons.home_outlined,
                            selectedIcon: Icons.home,
                          ),
                        ),
                        Expanded(
                          child: _navigationOption(
                            index: 1,
                            label: 'Bookings',
                            icon: Icons.calendar_month_outlined,
                            selectedIcon: Icons.calendar_month,
                          ),
                        ),
                        Expanded(
                          child: _navigationOption(
                            index: 2,
                            label: 'Concierge',
                            icon: Icons.headset_mic_outlined,
                            selectedIcon: Icons.headset_mic,
                          ),
                        ),
                        Expanded(
                          child: _navigationOption(
                            index: 3,
                            label: 'Shop',
                            icon: Icons.shopping_bag_outlined,
                            selectedIcon: Icons.shopping_bag,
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

  // Desktop navigation panel
  Widget _buildDesktopNavigation() {
    return Container(
      width: 210,
      color: darkBlue,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(10, 10, 10, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OCEANSIDE RESORT',
                      style: TextStyle(
                        color: white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'PARADISE RETREAT',
                      style: TextStyle(
                        color: cardBlue,
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              _desktopNavigationOption(
                index: 0,
                label: 'Home',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
              ),
              _desktopNavigationOption(
                index: 1,
                label: 'Bookings',
                icon: Icons.calendar_month_outlined,
                selectedIcon: Icons.calendar_month,
              ),
              _desktopNavigationOption(
                index: 2,
                label: 'Concierge',
                icon: Icons.headset_mic_outlined,
                selectedIcon: Icons.headset_mic,
              ),
              _desktopNavigationOption(
                index: 3,
                label: 'Shop',
                icon: Icons.shopping_bag_outlined,
                selectedIcon: Icons.shopping_bag,
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.all(10),
                child: Text(
                  'Welcome to Oceanside Resort',
                  style: TextStyle(color: cardBlue, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _desktopNavigationOption({
    required int index,
    required String label,
    required IconData icon,
    required IconData selectedIcon,
  }) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF526783) : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            children: [
              Icon(isSelected ? selectedIcon : icon, color: white, size: 21),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  color: white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navigationOption({
    required int index,
    required String label,
    required IconData icon,
    required IconData selectedIcon,
  }) {
    final isSelected = _selectedIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(5),
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 58,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF526783) : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? selectedIcon : icon, color: white, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                color: white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConcierge() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;
        final bubbleWidth = isDesktop ? 650.0 : constraints.maxWidth * 0.75;

        return Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=1400&q=85',
              ),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.40),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 24 : 12),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isDesktop ? 25 : 18,
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Make yourself at home',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: white,
                                  fontSize: isDesktop ? 32 : 26,
                                  fontWeight: FontWeight.w600,
                                  shadows: const [
                                    Shadow(
                                      color: Colors.black54,
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'How can we help you today?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: white,
                                  fontSize: 16,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black54,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(isDesktop ? 20 : 14),
                            decoration: BoxDecoration(
                              color: lightCream,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Column(
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _questionButton(
                                      'Check-in',
                                      'What time is check-in?',
                                    ),
                                    _questionButton(
                                      'Check-out',
                                      'What time is check-out?',
                                    ),
                                    _questionButton(
                                      'Wi-Fi',
                                      'What is the Wi-Fi information?',
                                    ),
                                    _questionButton(
                                      'Attractions',
                                      'What attractions are nearby?',
                                    ),
                                    _questionButton(
                                      'Room Service',
                                      'Can I request room service?',
                                    ),
                                  ],
                                ),

                                const Divider(height: 24, color: cardBlue),
                                Expanded(
                                  child: ListView.builder(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    itemCount: _messages.length,
                                    itemBuilder: (context, index) {
                                      final message = _messages[index];

                                      return Align(
                                        alignment: message.fromGuest
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        child: Container(
                                          constraints: BoxConstraints(
                                            maxWidth: bubbleWidth,
                                          ),
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: message.fromGuest
                                                ? darkBlue
                                                : cardBlue,
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: Text(
                                            message.text,
                                            style: TextStyle(
                                              color: message.fromGuest
                                                  ? white
                                                  : darkBlue,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const Divider(height: 20, color: cardBlue),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controller,
                                        style: const TextStyle(
                                          color: darkBlue,
                                          fontSize: 14,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Ask the concierge...',
                                          hintStyle: const TextStyle(
                                            color: mutedText,
                                          ),
                                          filled: true,
                                          fillColor: white,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                            borderSide: const BorderSide(
                                              color: cardBlue,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                            borderSide: const BorderSide(
                                              color: darkBlue,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                        onSubmitted: (_) => _send(),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: () => _send(),
                                      icon: const Icon(Icons.send),
                                      color: white,
                                      style: IconButton.styleFrom(
                                        backgroundColor: darkBlue,
                                      ),
                                      tooltip: 'Send',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _questionButton(String label, String question) {
    return ActionChip(
      label: Text(label),
      backgroundColor: white,
      side: const BorderSide(color: cardBlue),
      labelStyle: const TextStyle(color: darkBlue, fontSize: 12),
      onPressed: () => _send(question),
    );
  }
}

class ChatMessage {
  final String text;
  final bool fromGuest;

  const ChatMessage(this.text, this.fromGuest);
}
