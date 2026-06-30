import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'ANALYTICS',
          style: GoogleFonts.playfairDisplay(
            color: goldColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: goldColor,
              ),
            );
          }

          // Date boundaries
          final now = DateTime.now();
          final todayStart = DateTime(
              now.year, now.month, now.day);
          final thisMonthStart =
          DateTime(now.year, now.month, 1);
          final lastMonthStart = DateTime(
              now.year, now.month - 1, 1);
          final lastMonthEnd =
          DateTime(now.year, now.month, 0);

          // Counters
          int todayOrders = 0;
          double todayRevenue = 0;
          int thisMonthOrders = 0;
          double thisMonthRevenue = 0;
          int lastMonthOrders = 0;
          double lastMonthRevenue = 0;
          Map<String, int> itemCounts = {};
          List<int> last7Days =
          List.filled(7, 0);

          // Day labels
          List<String> dayLabels = [];
          for (int i = 6; i >= 0; i--) {
            final day = now.subtract(
                Duration(days: i));
            const days = [
              'Mon', 'Tue', 'Wed',
              'Thu', 'Fri', 'Sat', 'Sun'
            ];
            dayLabels
                .add(days[day.weekday - 1]);
          }

          if (snapshot.hasData) {
            for (var doc
            in snapshot.data!.docs) {
              final data = doc.data()
              as Map<String, dynamic>;

              if (data['orderTime'] == null)
                continue;

              final timestamp =
              data['orderTime'] as Timestamp;
              final orderDate =
              timestamp.toDate();
              final orderDay = DateTime(
                orderDate.year,
                orderDate.month,
                orderDate.day,
              );

              // Only count Delivered for revenue
              final isDelivered =
                  (data['status'] ?? '')
                      .toString()
                      .trim() ==
                      'Delivered';
              final price =
              (data['totalPrice'] ?? 0)
                  .toDouble();

              // Today — count all orders
              if (orderDay == todayStart) {
                todayOrders++;
                if (isDelivered) {
                  todayRevenue += price;
                }
              }

              // This month
              if (!orderDate
                  .isBefore(thisMonthStart)) {
                thisMonthOrders++;
                if (isDelivered) {
                  thisMonthRevenue += price;
                }
              }

              // Last month
              if (!orderDate.isBefore(
                  lastMonthStart) &&
                  !orderDate.isAfter(
                      lastMonthEnd)) {
                lastMonthOrders++;
                if (isDelivered) {
                  lastMonthRevenue += price;
                }
              }

              // 7 day trend
              for (int i = 6; i >= 0; i--) {
                final day = DateTime(
                  now.year,
                  now.month,
                  now.day,
                ).subtract(Duration(days: i));
                if (orderDay == day) {
                  last7Days[6 - i]++;
                }
              }

              // Best seller — only Delivered
              if (isDelivered &&
                  data['items'] != null) {
                for (var item
                in data['items'] as List) {
                  final itemMap = item
                  as Map<String, dynamic>;
                  final name =
                      itemMap['name'] ?? 'Unknown';
                  final qty =
                  (itemMap['qty'] ?? 1) as int;
                  itemCounts[name] =
                      (itemCounts[name] ?? 0) +
                          qty;
                }
              }
            }
          }

          // Average order value
          double avgOrderValue = 0;
          final deliveredCount = itemCounts
              .values
              .fold(0, (a, b) => a + b);
          if (thisMonthOrders > 0) {
            avgOrderValue =
                thisMonthRevenue / thisMonthOrders;
          }

          // Best seller
          String bestSeller = '';
          int bestSellerCount = 0;
          if (itemCounts.isNotEmpty) {
            final sorted = itemCounts.entries
                .toList()
              ..sort((a, b) =>
                  b.value.compareTo(a.value));
            bestSeller = sorted.first.key;
            bestSellerCount = sorted.first.value;
          }

          // Max for chart
          final maxOrders = last7Days.reduce(
                  (a, b) => a > b ? a : b);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                const SizedBox(height: 8),

                // SECTION 1 — Today
                _AnalyticsCard(
                  icon: Icons.today,
                  title: 'Today',
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricBox(
                          label: 'Orders',
                          value: todayOrders == 0
                              ? '0 orders today'
                              : '$todayOrders orders today',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricBox(
                          label: 'Revenue',
                          value:
                          'Rs. ${todayRevenue.toStringAsFixed(0)}',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // SECTION 2 — This Month
                _AnalyticsCard(
                  icon: Icons.calendar_month,
                  title: 'This Month',
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricBox(
                          label: 'Orders',
                          value:
                          '$thisMonthOrders orders',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricBox(
                          label: 'Revenue',
                          value:
                          'Rs. ${thisMonthRevenue.toStringAsFixed(0)}',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // SECTION 3 — Growth
                _AnalyticsCard(
                  icon: Icons.trending_up,
                  title: 'Growth vs Last Month',
                  child: Column(
                    children: [
                      _GrowthRow(
                        label: 'Orders',
                        lastValue:
                        '$lastMonthOrders orders',
                        thisValue:
                        '$thisMonthOrders orders',
                        lastCount: lastMonthOrders
                            .toDouble(),
                        thisCount: thisMonthOrders
                            .toDouble(),
                      ),
                      const SizedBox(height: 12),
                      Divider(
                          color: greyColor
                              .withOpacity(0.3)),
                      const SizedBox(height: 12),
                      _GrowthRow(
                        label: 'Revenue',
                        lastValue:
                        'Rs. ${lastMonthRevenue.toStringAsFixed(0)}',
                        thisValue:
                        'Rs. ${thisMonthRevenue.toStringAsFixed(0)}',
                        lastCount: lastMonthRevenue,
                        thisCount: thisMonthRevenue,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // SECTION 4 — Best Seller
                _AnalyticsCard(
                  icon: Icons.emoji_events,
                  title: 'Best Selling Item',
                  child: bestSeller.isEmpty
                      ? Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [
                      Text(
                        'No best seller yet',
                        style:
                        GoogleFonts.lato(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.bold,
                          color: blackColor,
                        ),
                      ),
                      const SizedBox(
                          height: 4),
                      Text(
                        'Complete a few delivered orders\nto see your most popular item.',
                        style:
                        GoogleFonts.lato(
                          fontSize: 12,
                          color: greyColor,
                          height: 1.5,
                        ),
                      ),
                    ],
                  )
                      : Row(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          bestSeller,
                          style:
                          GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.bold,
                            color: blackColor,
                          ),
                        ),
                      ),
                      Container(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration:
                        BoxDecoration(
                          color: goldColor
                              .withOpacity(
                              0.15),
                          borderRadius:
                          BorderRadius
                              .circular(
                              20),
                        ),
                        child: Text(
                          '$bestSellerCount orders',
                          style:
                          GoogleFonts.lato(
                            fontSize: 13,
                            color: goldColor,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // SECTION 5 — Average Order
                _AnalyticsCard(
                  icon: Icons.attach_money,
                  title: 'Average Order Value',
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rs. ${avgOrderValue.toStringAsFixed(0)}',
                        style: GoogleFonts.lato(
                          fontSize: 28,
                          fontWeight:
                          FontWeight.bold,
                          color: blackColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'per order this month',
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          color: greyColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // SECTION 6 — 7 Day Chart
                _AnalyticsCard(
                  icon: Icons.bar_chart,
                  title: 'Last 7 Days',
                  child: Column(
                    children: [

                      SizedBox(
                        height: 150,
                        child: Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceAround,
                          children: List.generate(
                            7,
                                (index) {
                              final count =
                              last7Days[index];
                              final barHeight =
                              maxOrders == 0
                                  ? 4.0
                                  : (count /
                                  maxOrders) *
                                  110 +
                                  4;

                              return Column(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .end,
                                children: [
                                  if (count > 0)
                                    Text(
                                      '$count',
                                      style: GoogleFonts
                                          .lato(
                                        fontSize: 10,
                                        color:
                                        goldColor,
                                        fontWeight:
                                        FontWeight
                                            .bold,
                                      ),
                                    ),
                                  const SizedBox(
                                      height: 4),
                                  Container(
                                    width: 28,
                                    height:
                                    barHeight,
                                    decoration:
                                    BoxDecoration(
                                      color: count >
                                          0
                                          ? goldColor
                                          : greyColor
                                          .withOpacity(
                                          0.3),
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                          6),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Day labels
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceAround,
                        children: dayLabels
                            .map((day) => SizedBox(
                          width: 32,
                          child: Text(
                            day,
                            textAlign:
                            TextAlign
                                .center,
                            style:
                            GoogleFonts
                                .lato(
                              fontSize: 11,
                              color:
                              greyColor,
                            ),
                          ),
                        ))
                            .toList(),
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Analytics card wrapper
class _AnalyticsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _AnalyticsCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  color: goldColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.lato(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: greyColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
              color: greyColor.withOpacity(0.2)),
          const SizedBox(height: 12),
          Divider(
              color: greyColor.withOpacity(0.2)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// Metric box
class _MetricBox extends StatelessWidget {
  final String label;
  final String value;

  const _MetricBox({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: creamColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.lato(
              fontSize: 12,
              color: greyColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.lato(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: blackColor,
            ),
          ),
        ],
      ),
    );
  }
}

// Growth row with smart percentage
class _GrowthRow extends StatelessWidget {
  final String label;
  final String lastValue;
  final String thisValue;
  final double lastCount;
  final double thisCount;

  const _GrowthRow({
    required this.label,
    required this.lastValue,
    required this.thisValue,
    required this.lastCount,
    required this.thisCount,
  });

  @override
  Widget build(BuildContext context) {

    // Smart growth calculation
    String growthLabel;
    Color growthColor;

    if (lastCount == 0 && thisCount == 0) {
      growthLabel = 'No data';
      growthColor = greyColor;
    } else if (lastCount == 0 &&
        thisCount > 0) {
      growthLabel = 'New Business 🎉';
      growthColor = greenColor;
    } else {
      final growth =
          ((thisCount - lastCount) / lastCount) *
              100;
      final isPositive = growth >= 0;
      growthColor =
      isPositive ? greenColor : redColor;
      final arrow = isPositive ? '▲' : '▼';
      growthLabel =
      '$arrow ${growth.abs().toStringAsFixed(1)}%';
    }

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: blackColor,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Last Month',
                  style: GoogleFonts.lato(
                    fontSize: 11,
                    color: greyColor,
                  ),
                ),
                Text(
                  lastValue,
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    color: blackColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.arrow_forward,
              color: greyColor,
              size: 16,
            ),
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'This Month',
                  style: GoogleFonts.lato(
                    fontSize: 11,
                    color: greyColor,
                  ),
                ),
                Text(
                  thisValue,
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    color: blackColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color:
                growthColor.withOpacity(0.15),
                borderRadius:
                BorderRadius.circular(20),
              ),
              child: Text(
                growthLabel,
                style: GoogleFonts.lato(
                  fontSize: 12,
                  color: growthColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}