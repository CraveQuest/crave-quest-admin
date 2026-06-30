import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamColor,
      appBar: AppBar(
        backgroundColor: blackColor,
        automaticallyImplyLeading: false,
        title: Text(
          'CRAVE QUEST ADMIN',
          style: GoogleFonts.playfairDisplay(
            color: goldColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: goldColor,
            ),
            onPressed: () =>
                _showLogoutDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 10),

            Text(
              'Welcome back, Amna! 👋',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: blackColor,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              "Here's an overview of your bakery today.",
              style: GoogleFonts.lato(
                fontSize: 13,
                color: greyColor,
              ),
            ),

            const SizedBox(height: 20),

            const _QuickStatsBar(),

            const SizedBox(height: 24),

            Text(
              'Quick Actions',
              style: GoogleFonts.lato(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: greyColor,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics:
              const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [

                _DashboardCard(
                  icon: Icons.receipt_long,
                  title: 'Orders',
                  subtitle: 'View & manage',
                  color: blackColor,
                  onTap: () => Navigator.pushNamed(
                      context, '/orders'),
                ),

                _StoreCard(),

                _DashboardCard(
                  icon: Icons.bar_chart,
                  title: 'Analytics',
                  subtitle: 'Sales & growth',
                  color: goldColor,
                  onTap: () => Navigator.pushNamed(
                      context, '/analytics'),
                ),

                _DashboardCard(
                  icon: Icons.settings,
                  title: 'Settings',
                  subtitle: 'Coming soon',
                  color: const Color(0xFF424242),
                  onTap: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text('Coming soon!'),
                        ),
                      ),
                ),

              ],
            ),

            const SizedBox(height: 24),

            _RecentOrdersSection(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Logout?',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: blackColor,
          ),
        ),
        content: Text(
          'Are you sure you want to logout from Crave Quest Admin?',
          style: GoogleFonts.lato(color: greyColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.lato(
                color: greyColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(
                    context, '/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: blackColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Logout',
              style: GoogleFonts.lato(
                color: goldColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Quick Stats Bar
class _QuickStatsBar extends StatelessWidget {
  const _QuickStatsBar();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .snapshots(),
      builder: (context, snapshot) {

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Container(
            height: 80,
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius:
              BorderRadius.circular(16),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: goldColor,
              ),
            ),
          );
        }

        int totalOrders = 0;
        int todayOrders = 0;

        if (snapshot.hasData) {
          final docs = snapshot.data!.docs;
          totalOrders = docs.length;

          final now = DateTime.now();
          final todayStart = DateTime(
              now.year, now.month, now.day);

          for (var doc in docs) {
            final data =
            doc.data() as Map<String, dynamic>;
            if (data['orderTime'] != null) {
              final timestamp =
              data['orderTime'] as Timestamp;
              final orderDate = timestamp.toDate();
              if (orderDate.isAfter(todayStart)) {
                todayOrders++;
              }
            }
          }
        }

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('store')
              .doc('status')
              .snapshots(),
          builder: (context, storeSnapshot) {
            bool isOpen = true;
            if (storeSnapshot.hasData &&
                storeSnapshot.data!.exists) {
              final data = storeSnapshot.data!
                  .data() as Map<String, dynamic>;
              isOpen = data['isOpen'] ?? true;
            }

            return Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: blackColor,
                borderRadius:
                BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceAround,
                children: [

                  // Today's Orders
                  _StatItem(
                    value: todayOrders.toString(),
                    label: "Today's Orders",
                    color: goldColor,
                    isLarge: true,
                  ),

                  Container(
                    height: 45,
                    width: 1,
                    color: whiteColor.withOpacity(0.2),
                  ),

                  // Total Orders
                  _StatItem(
                    value: totalOrders.toString(),
                    label: 'Total Orders',
                    color: whiteColor,
                    isLarge: false,
                  ),

                  Container(
                    height: 45,
                    width: 1,
                    color: whiteColor.withOpacity(0.2),
                  ),

                  // Store status
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(
                        context, '/store'),
                    child: _StatItem(
                      value: isOpen
                          ? '🟢 Open'
                          : '🔴 Closed',
                      label: 'Store',
                      color: isOpen
                          ? greenColor
                          : redColor,
                      isLarge: false,
                    ),
                  ),

                ],
              ),
            );
          },
        );
      },
    );
  }
}

// Stat item widget
class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final bool isLarge;

  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
    required this.isLarge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.lato(
            fontSize: isLarge ? 26 : 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: isLarge ? 11 : 10,
            color: greyColor,
          ),
        ),
      ],
    );
  }
}

// Store card with live status
class _StoreCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('store')
          .doc('status')
          .snapshots(),
      builder: (context, snapshot) {
        bool isOpen = true;
        if (snapshot.hasData &&
            snapshot.data!.exists) {
          final data = snapshot.data!.data()
          as Map<String, dynamic>;
          isOpen = data['isOpen'] ?? true;
        }

        return GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, '/store'),
          child: Container(
            decoration: BoxDecoration(
              color: isOpen ? greenColor : redColor,
              borderRadius:
              BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (isOpen
                      ? greenColor
                      : redColor)
                      .withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(Icons.store,
                      size: 40, color: whiteColor),
                  const SizedBox(height: 10),
                  Text(
                    isOpen
                        ? '🟢 Store Open'
                        : '🔴 Store Closed',
                    style: GoogleFonts.lato(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: whiteColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to change',
                    style: GoogleFonts.lato(
                      fontSize: 11,
                      color:
                      whiteColor.withOpacity(0.8),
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
}

// Recent Orders Section
class _RecentOrdersSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
                color: goldColor),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('📦',
                    style:
                    TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No Orders Yet',
                      style: GoogleFonts.lato(
                        fontWeight: FontWeight.bold,
                        color: blackColor,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'New orders will appear here automatically.',
                      style: GoogleFonts.lato(
                        color: greyColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        return Column(
          children: [

            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Orders',
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: greyColor,
                    letterSpacing: 1,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(
                      context, '/orders'),
                  child: Text(
                    'See all →',
                    style: GoogleFonts.lato(
                      fontSize: 13,
                      color: goldColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            ...snapshot.data!.docs.map((doc) {
              final data =
              doc.data() as Map<String, dynamic>;
              final status =
                  data['status'] ?? 'Pending';
              final orderId =
              doc.id.substring(0, 6).toUpperCase();

              String timeStr = '';
              if (data['orderTime'] != null) {
                final timestamp =
                data['orderTime'] as Timestamp;
                final dt = timestamp.toDate();
                final hour = dt.hour > 12
                    ? dt.hour - 12
                    : (dt.hour == 0 ? 12 : dt.hour);
                final minute = dt.minute
                    .toString()
                    .padLeft(2, '0');
                final ampm =
                dt.hour >= 12 ? 'PM' : 'AM';
                timeStr =
                'Today • $hour:$minute $ampm';
              }

              Color statusColor = Colors.orange;
              if (status == 'Preparing') {
                statusColor = Colors.blue;
              } else if (status == 'Delivered') {
                statusColor = greenColor;
              }

              return GestureDetector(
                onTap: () => Navigator.pushNamed(
                    context, '/orders'),
                child: Container(
                  margin: const EdgeInsets.only(
                      bottom: 10),
                  padding:
                  const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: whiteColor,
                    borderRadius:
                    BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [

                      Container(
                        padding:
                        const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: blackColor,
                          borderRadius:
                          BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.receipt,
                          color: goldColor,
                          size: 20,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '#$orderId  ',
                                  style: GoogleFonts.lato(
                                    fontSize: 11,
                                    color: goldColor,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    data['customerName'] ??
                                        'Customer',
                                    style: GoogleFonts.lato(
                                      fontWeight:
                                      FontWeight.bold,
                                      fontSize: 14,
                                      color: blackColor,
                                    ),
                                    overflow:
                                    TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              data['itemsSummary'] ??
                                  'Order items',
                              style: GoogleFonts.lato(
                                fontSize: 12,
                                color: greyColor,
                              ),
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                            ),
                            if (timeStr.isNotEmpty)
                              Text(
                                timeStr,
                                style: GoogleFonts.lato(
                                  fontSize: 11,
                                  color: greyColor,
                                ),
                              ),
                          ],
                        ),
                      ),

                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor
                                  .withOpacity(0.15),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: GoogleFonts.lato(
                                fontSize: 11,
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rs. ${data['totalPrice'] ?? 0}',
                            style: GoogleFonts.lato(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: blackColor,
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                ),
              );
            }),

          ],
        );
      },
    );
  }
}

// Dashboard card
class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 40, color: whiteColor),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: whiteColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.lato(
                  fontSize: 11,
                  color: whiteColor.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}