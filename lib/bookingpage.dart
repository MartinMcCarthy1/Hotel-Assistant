
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  static const Color pageBackground = Color(0xFFFFF4EE);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color darkBlue = Color(0xFF263B53);
  static const Color cardBlue = Color(0xFFD7DCE8);
  static const Color bodyText = Color(0xFF465568);
  static const Color mutedText = Color(0xFF536174);
  static const Color white = Color(0xFFFFFFFF);

  DateTime? checkIn;
  DateTime? checkOut;
  int guests = 1;

  String roomType = 'Double Room';
  bool isBooking = false;

  final TextEditingController additionalRequestsController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    final tomorrow = DateTime.now().add(const Duration(days: 1));

    checkIn = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    checkOut = checkIn!.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    additionalRequestsController.dispose();
    super.dispose();
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  int get numberOfNights {
    if (checkIn == null || checkOut == null) return 0;
    return checkOut!.difference(checkIn!).inDays;
  }

  Future<void> selectDate(bool choosingCheckIn) async {
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    final firstDate = choosingCheckIn
        ? DateTime(today.year, today.month, today.day)
        : checkIn!.add(const Duration(days: 1));

    final startingDate = choosingCheckIn
        ? checkIn ?? tomorrow
        : checkOut ?? firstDate;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: startingDate.isBefore(firstDate) ? firstDate : startingDate,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 2),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: darkBlue,
              onPrimary: cardBackground,
              surface: cardBackground,
              onSurface: darkBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;

    setState(() {
      if (choosingCheckIn) {
        checkIn = pickedDate;

        if (checkOut == null || !checkOut!.isAfter(pickedDate)) {
          checkOut = pickedDate.add(const Duration(days: 1));
        }
      } else {
        checkOut = pickedDate;
      }
    });
  }

  void changeGuests(int amount) {
    setState(() {
      guests = (guests + amount).clamp(1, 10);
    });
  }

  Future<void> bookStay() async {
    if (checkIn == null || checkOut == null || numberOfNights <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select valid booking dates.'),
        ),
      );
      return;
    }

    setState(() {
      isBooking = true;
    });

    try {
      await FirebaseFirestore.instance.collection('bookings').add({
        'checkIn': Timestamp.fromDate(checkIn!),
        'checkOut': Timestamp.fromDate(checkOut!),
        'guests': guests,
        'roomType': roomType,
        'additionalRequests': additionalRequestsController.text.trim(),
        'numberOfNights': numberOfNights,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'Pending',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your booking has been saved successfully!'),
          duration: Duration(seconds: 3),
        ),
      );

      setState(() {
        isBooking = false;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your booking: $error'),
          duration: const Duration(seconds: 5),
        ),
      );

      setState(() {
        isBooking = false;
      });
    }
  }

  Widget buildDateCard({
    required String title,
    required String date,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: cardBlue),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: darkBlue, size: 19),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 13,
                      fontFamily: 'Arial',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                date,
                style: const TextStyle(
                  color: darkBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFamily: 'Arial',
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Tap to change',
                style: TextStyle(
                  color: bodyText,
                  fontSize: 11,
                  fontFamily: 'Arial',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildGuestSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: cardBlue),
      ),
      child: Row(
        children: [
          const Icon(Icons.people_outline, color: darkBlue, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Guests',
                  style: TextStyle(
                    color: darkBlue,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Arial',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$guests ${guests == 1 ? 'person' : 'people'}',
                  style: const TextStyle(
                    color: bodyText,
                    fontSize: 13,
                    fontFamily: 'Arial',
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: guests > 1 ? () => changeGuests(-1) : null,
            icon: const Icon(Icons.remove_circle_outline),
            color: darkBlue,
            disabledColor: mutedText,
          ),
          Text(
            '$guests',
            style: const TextStyle(
              color: darkBlue,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              fontFamily: 'Arial',
            ),
          ),
          IconButton(
            onPressed: guests < 10 ? () => changeGuests(1) : null,
            icon: const Icon(Icons.add_circle_outline),
            color: darkBlue,
            disabledColor: mutedText,
          ),
        ],
      ),
    );
  }

  Widget buildRoomSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SELECT YOUR ROOM',
          style: TextStyle(
            color: bodyText,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
            fontFamily: 'Arial',
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: cardBlue),
          ),
          child: DropdownButtonFormField<String>(
            value: roomType,
            decoration: const InputDecoration(
              border: InputBorder.none,
            ),
            dropdownColor: cardBlue,
            icon: const Icon(Icons.keyboard_arrow_down, color: darkBlue),
            style: const TextStyle(
              color: darkBlue,
              fontSize: 14,
              fontFamily: 'Arial',
            ),
            items: const [
              DropdownMenuItem(
                value: 'Single Room',
                child: Text('Single Room'),
              ),
              DropdownMenuItem(
                value: 'Double Room',
                child: Text('Double Room'),
              ),
              DropdownMenuItem(
                value: 'Twin Room',
                child: Text('Twin Room'),
              ),
              DropdownMenuItem(
                value: 'Family Room',
                child: Text('Family Room'),
              ),
              DropdownMenuItem(
                value: 'Suite',
                child: Text('Suite'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  roomType = value;
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget buildAdditionalRequests() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ADDITIONAL REQUESTS',
          style: TextStyle(
            color: bodyText,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
            fontFamily: 'Arial',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: additionalRequestsController,
          maxLines: 4,
          onChanged: (value) {
            setState(() {});
          },
          style: const TextStyle(
            color: darkBlue,
            fontSize: 14,
            fontFamily: 'Arial',
          ),
          decoration: InputDecoration(
            hintText: 'Let us know if you have any special requests...',
            hintStyle: const TextStyle(
              color: mutedText,
              fontSize: 13,
              fontFamily: 'Arial',
            ),
            filled: true,
            fillColor: cardBackground,
            contentPadding: const EdgeInsets.all(15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: cardBlue),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: darkBlue),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSummaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: bodyText,
              fontSize: 13,
              fontFamily: 'Arial',
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: darkBlue,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: 'Arial',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSummaryCard() {
    final requests = additionalRequestsController.text.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBlue,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSummaryRow('Check-in', formatDate(checkIn)),
          buildSummaryRow('Check-out', formatDate(checkOut)),
          buildSummaryRow('Guests', '$guests'),
          buildSummaryRow('Room type', roomType),
          buildSummaryRow('Length of stay', '$numberOfNights nights'),
          buildSummaryRow(
            'Additional requests',
            requests.isEmpty ? 'None' : requests,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardBlue,
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: darkBlue, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Check-in is available from 3:00 PM. Check-out is by 10:00 AM.',
                    style: TextStyle(
                      color: darkBlue,
                      fontSize: 12,
                      height: 1.3,
                      fontFamily: 'Arial',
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

  Widget buildDateSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CHOOSE YOUR DATES',
          style: TextStyle(
            color: bodyText,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
            fontFamily: 'Arial',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            buildDateCard(
              title: 'Check-in',
              date: formatDate(checkIn),
              icon: Icons.login,
              onTap: () => selectDate(true),
            ),
            const SizedBox(width: 12),
            buildDateCard(
              title: 'Check-out',
              date: formatDate(checkOut),
              icon: Icons.logout,
              onTap: () => selectDate(false),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildBookingSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'BOOKING SUMMARY',
          style: TextStyle(
            color: bodyText,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
            fontFamily: 'Arial',
          ),
        ),
        const SizedBox(height: 12),
        buildSummaryCard(),
      ],
    );
  }

  Widget buildBookButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isBooking ? null : bookStay,
        style: ElevatedButton.styleFrom(
          backgroundColor: darkBlue,
          foregroundColor: white,
          disabledBackgroundColor: mutedText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        child: isBooking
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: white,
                ),
              )
            : const Text(
                'BOOK YOUR STAY',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontFamily: 'Arial',
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Builder(
        builder: (context) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 850;

              return Container(
                width: double.infinity,
                height: double.infinity,
                color: pageBackground,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1050),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          const Text(
                            'Book your stay',
                            style: TextStyle(
                              color: darkBlue,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Georgia',
                            ),
                          ),
                          const SizedBox(height: 25),
                          if (isDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      buildDateSelection(),
                                      const SizedBox(height: 12),
                                      buildGuestSelector(),
                                      const SizedBox(height: 20),
                                      buildRoomSelector(),
                                      const SizedBox(height: 20),
                                      buildAdditionalRequests(),
                                      const SizedBox(height: 20),
                                      buildBookButton(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 2,
                                  child: buildBookingSummary(),
                                ),
                              ],
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildDateSelection(),
                                const SizedBox(height: 12),
                                buildGuestSelector(),
                                const SizedBox(height: 20),
                                buildRoomSelector(),
                                const SizedBox(height: 20),
                                buildAdditionalRequests(),
                                const SizedBox(height: 25),
                                buildBookingSummary(),
                                const SizedBox(height: 20),
                                buildBookButton(),
                              ],
                            ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
