import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';

class StoreControlScreen extends StatelessWidget {
  const StoreControlScreen({super.key});

  // Format timestamp to readable string
  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) return 'Never';
    final dt = timestamp.toDate();
    final now = DateTime.now();
    final today = DateTime(
        now.year, now.month, now.day);
    final yesterday = today.subtract(
        const Duration(days: 1));
    final dtDate = DateTime(
        dt.year, dt.month, dt.day);

    final hour = dt.hour > 12
        ? dt.hour - 12
        : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute
        .toString()
        .padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $ampm';

    if (dtDate == today) {
      return 'Today • $timeStr';
    } else if (dtDate == yesterday) {
      return 'Yesterday • $timeStr';
    } else {
      return '${dt.day}/${dt.month}/${dt.year} • $timeStr';
    }
  }

  // Toggle store status
  Future<void> _toggleStore(
      BuildContext context,
      bool currentStatus,
      ) async {
    final newStatus = !currentStatus;
    try {
      await FirebaseFirestore.instance
          .collection('store')
          .doc('status')
          .update({
        'isOpen': newStatus,
        'lastUpdated': Timestamp.now(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              newStatus
                  ? 'Store is now Open! 🟢'
                  : 'Store is now Closed 🔴',
              style: GoogleFonts.lato(
                  color: whiteColor),
            ),
            backgroundColor: newStatus
                ? greenColor
                : redColor,
            behavior:
            SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Failed to update store status!',
              style: GoogleFonts.lato(
                  color: whiteColor),
            ),
            backgroundColor: redColor,
          ),
        );
      }
    }
  }

  // Show confirmation dialog
  void _showConfirmDialog(
      BuildContext context,
      bool currentStatus,
      ) {
    final isClosing = currentStatus;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
        title: Text(
          isClosing
              ? 'Temporarily Close Store?'
              : 'Open Store?',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: blackColor,
            fontSize: 18,
          ),
        ),
        content: Text(
          isClosing
              ? 'Customers will still be able to browse the menu, but they won\'t be able to place new orders.'
              : 'Customers will be able to browse the menu and place new orders.',
          style: GoogleFonts.lato(
            color: greyColor,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          // Cancel
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.lato(
                color: greyColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Confirm
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _toggleStore(
                  context, currentStatus);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isClosing
                  ? redColor
                  : greenColor,
              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isClosing
                  ? 'Close Store'
                  : 'Open Store',
              style: GoogleFonts.lato(
                color: whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamColor,
      appBar: AppBar(
        backgroundColor: blackColor,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: goldColor,
          ),
          onPressed: () =>
              Navigator.pop(context),
        ),
        title: Text(
          'STORE CONTROL',
          style: GoogleFonts.playfairDisplay(
            color: goldColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('store')
            .doc('status')
            .snapshots(),
        builder: (context, snapshot) {

          // Loading
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: goldColor,
              ),
            );
          }

          // Get store data
          bool isOpen = true;
          Timestamp? lastUpdated;

          if (snapshot.hasData &&
              snapshot.data!.exists) {
            final data = snapshot.data!.data()
            as Map<String, dynamic>;
            isOpen = data['isOpen'] ?? true;
            lastUpdated =
            data['lastUpdated'] as Timestamp?;
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [

                const SizedBox(height: 20),

                // Main status card
                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: isOpen
                        ? greenColor
                        .withOpacity(0.1)
                        : redColor
                        .withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(24),
                    border: Border.all(
                      color: isOpen
                          ? greenColor
                          : redColor,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [

                      // Status icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: isOpen
                              ? greenColor
                              : redColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isOpen
                              ? Icons.store
                              : Icons.store_mall_directory,
                          color: whiteColor,
                          size: 40,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Status text
                      Text(
                        isOpen
                            ? 'STORE OPEN'
                            : 'STORE CLOSED',
                        style: GoogleFonts
                            .playfairDisplay(
                          fontSize: 28,
                          fontWeight:
                          FontWeight.bold,
                          color: isOpen
                              ? greenColor
                              : redColor,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Status description
                      Text(
                        isOpen
                            ? 'Customers can browse the menu\nand place new orders.'
                            : 'Customers can browse the menu\nbut cannot place new orders.',
                        textAlign:
                        TextAlign.center,
                        style: GoogleFonts.lato(
                          fontSize: 14,
                          color: greyColor,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Last updated
                      if (lastUpdated != null)
                        Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? greenColor
                                .withOpacity(
                                0.15)
                                : redColor
                                .withOpacity(
                                0.15),
                            borderRadius:
                            BorderRadius
                                .circular(20),
                          ),
                          child: Row(
                            mainAxisSize:
                            MainAxisSize.min,
                            children: [
                              Icon(
                                Icons
                                    .access_time,
                                size: 14,
                                color: isOpen
                                    ? greenColor
                                    : redColor,
                              ),
                              const SizedBox(
                                  width: 6),
                              Text(
                                'Updated ${_formatTime(lastUpdated)}',
                                style:
                                GoogleFonts
                                    .lato(
                                  fontSize: 12,
                                  color: isOpen
                                      ? greenColor
                                      : redColor,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: greyColor
                            .withOpacity(0.3),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Toggle button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: isOpen
                      ? OutlinedButton.icon(
                    onPressed: () =>
                        _showConfirmDialog(
                            context, isOpen),
                    icon: const Icon(
                      Icons.close,
                      color: redColor,
                    ),
                    label: Text(
                      'Temporarily Close Store',
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                        color: redColor,
                      ),
                    ),
                    style: OutlinedButton
                        .styleFrom(
                      side: const BorderSide(
                        color: redColor,
                        width: 2,
                      ),
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(12),
                      ),
                    ),
                  )
                      : ElevatedButton.icon(
                    onPressed: () =>
                        _showConfirmDialog(
                            context, isOpen),
                    icon: const Icon(
                      Icons.store,
                      color: whiteColor,
                    ),
                    label: Text(
                      'Open Store',
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                        color: whiteColor,
                      ),
                    ),
                    style: ElevatedButton
                        .styleFrom(
                      backgroundColor:
                      greenColor,
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Info text
                Text(
                  isOpen
                      ? 'Closing the store will prevent new orders\nuntil you reopen it.'
                      : 'Opening the store will allow customers\nto place new orders immediately.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 12,
                    color: greyColor,
                    height: 1.5,
                  ),
                ),

              ],
            ),
          );
        },
      ),
    );
  }
}