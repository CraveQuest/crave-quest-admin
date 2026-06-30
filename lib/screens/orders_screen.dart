import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() =>
      _OrdersScreenState();
}

class _OrdersScreenState
    extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          'ORDERS',
          style: GoogleFonts.playfairDisplay(
            color: goldColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize:
          const Size.fromHeight(48),
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .snapshots(),
            builder: (context, snapshot) {
              int all = 0;
              int paymentPending = 0;
              int pending = 0;
              int preparing = 0;
              int delivered = 0;

              if (snapshot.hasData) {
                for (var doc
                in snapshot.data!.docs) {
                  final data = doc.data()
                  as Map<String, dynamic>;
                  final status =
                      data['status'] ?? '';
                  all++;
                  if (status ==
                      'Payment Pending') {
                    paymentPending++;
                  } else if (status ==
                      'Pending') {
                    pending++;
                  } else if (status ==
                      'Preparing') {
                    preparing++;
                  } else if (status ==
                      'Delivered') {
                    delivered++;
                  }
                }
              }

              return TabBar(
                controller: _tabController,
                indicatorColor: goldColor,
                labelColor: goldColor,
                unselectedLabelColor: greyColor,
                isScrollable: true,
                labelStyle: GoogleFonts.lato(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
                tabs: [
                  Tab(text: 'All ($all)'),
                  Tab(
                    child: Row(
                      children: [
                        Text(
                            'Payment ($paymentPending)'),
                        if (paymentPending > 0)
                          Container(
                            margin:
                            const EdgeInsets
                                .only(left: 4),
                            width: 8,
                            height: 8,
                            decoration:
                            const BoxDecoration(
                              color: Colors.red,
                              shape:
                              BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Tab(text: 'Pending ($pending)'),
                  Tab(
                      text:
                      'Preparing ($preparing)'),
                  Tab(
                      text:
                      'Delivered ($delivered)'),
                ],
              );
            },
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SimpleOrdersList(filter: 'all'),
          _SimpleOrdersList(
              filter: 'Payment Pending'),
          _SimpleOrdersList(filter: 'Pending'),
          _SimpleOrdersList(
              filter: 'Preparing'),
          _SimpleOrdersList(
              filter: 'Delivered'),
        ],
      ),
    );
  }
}

class _SimpleOrdersList extends StatelessWidget {
  final String filter;

  const _SimpleOrdersList({
    required this.filter,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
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

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: GoogleFonts.lato(
                  color: greyColor),
            ),
          );
        }

        if (!snapshot.hasData) {
          return _emptyState(filter);
        }

        // Filter in memory
        final allDocs = snapshot.data!.docs;
        final filteredDocs = filter == 'all'
            ? allDocs
            : allDocs.where((doc) {
          final data = doc.data()
          as Map<String, dynamic>;
          final status =
              data['status'] ?? '';
          return status == filter;
        }).toList();

        if (filteredDocs.isEmpty) {
          return _emptyState(filter);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final doc = filteredDocs[index];
            final data = doc.data()
            as Map<String, dynamic>;
            final status =
                data['status'] ?? 'Pending';
            final orderId = doc.id
                .substring(0, 6)
                .toUpperCase();

            String timeStr = '';
            if (data['orderTime'] != null) {
              final timestamp =
              data['orderTime'] as Timestamp;
              final dt = timestamp.toDate();
              final hour = dt.hour > 12
                  ? dt.hour - 12
                  : (dt.hour == 0
                  ? 12
                  : dt.hour);
              final minute = dt.minute
                  .toString()
                  .padLeft(2, '0');
              final ampm =
              dt.hour >= 12 ? 'PM' : 'AM';
              timeStr =
              'Today • $hour:$minute $ampm';
            }

            // Status colors
            Color statusColor = Colors.red;
            Color borderColor = Colors.red;
            if (status == 'Pending') {
              statusColor = Colors.orange;
              borderColor = Colors.orange;
            } else if (status == 'Preparing') {
              statusColor = Colors.blue;
              borderColor = Colors.blue;
            } else if (status == 'Delivered') {
              statusColor = greenColor;
              borderColor = greenColor;
            }

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OrderDetailScreen(
                          orderId: doc.id,
                          orderData: data,
                        ),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(
                    bottom: 12),
                decoration: BoxDecoration(
                  color: whiteColor,
                  borderRadius:
                  BorderRadius.circular(12),
                  border: Border(
                    left: BorderSide(
                      color: borderColor,
                      width: 4,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.05),
                      blurRadius: 4,
                      offset:
                      const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding:
                  const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          Text(
                            '#$orderId',
                            style:
                            GoogleFonts.lato(
                              fontSize: 12,
                              color: goldColor,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              if (timeStr
                                  .isNotEmpty)
                                Text(
                                  timeStr,
                                  style: GoogleFonts
                                      .lato(
                                    fontSize: 11,
                                    color:
                                    greyColor,
                                  ),
                                ),
                              const SizedBox(
                                  width: 8),
                              Container(
                                padding: const EdgeInsets
                                    .symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration:
                                BoxDecoration(
                                  color: statusColor
                                      .withOpacity(
                                      0.15),
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      20),
                                ),
                                child: Text(
                                  status,
                                  style: GoogleFonts
                                      .lato(
                                    fontSize: 11,
                                    color:
                                    statusColor,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        data['customerName'] ??
                            'Customer',
                        style: GoogleFonts.lato(
                          fontSize: 15,
                          fontWeight:
                          FontWeight.bold,
                          color: blackColor,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        data['itemsSummary'] ??
                            'Order items',
                        style: GoogleFonts.lato(
                          fontSize: 13,
                          color: greyColor,
                        ),
                        maxLines: 2,
                        overflow:
                        TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                data['deliveryType'] ==
                                    'Delivery'
                                    ? Icons
                                    .delivery_dining
                                    : Icons
                                    .store_mall_directory,
                                size: 14,
                                color: greyColor,
                              ),
                              const SizedBox(
                                  width: 4),
                              Text(
                                data['deliveryType'] ??
                                    'Pickup',
                                style: GoogleFonts
                                    .lato(
                                  fontSize: 12,
                                  color: greyColor,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Rs. ${data['totalPrice'] ?? 0}',
                            style:
                            GoogleFonts.lato(
                              fontSize: 15,
                              fontWeight:
                              FontWeight.bold,
                              color: blackColor,
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _emptyState(String filter) {
    String message = 'No orders yet';
    String subtitle =
        'New customer orders will\nappear here automatically.';

    if (filter == 'Payment Pending') {
      message = 'No payment pending';
      subtitle =
      'Orders waiting for payment\nconfirmation will appear here.';
    } else if (filter == 'Pending') {
      message = 'No pending orders';
      subtitle =
      'Orders with confirmed payment\nwill appear here.';
    } else if (filter == 'Preparing') {
      message = 'No orders being prepared';
      subtitle =
      'Orders you start preparing\nwill appear here.';
    } else if (filter == 'Delivered') {
      message = 'No delivered orders yet';
      subtitle =
      'Completed orders will\nappear here.';
    }

    return Center(
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,
        children: [
          const Text('📦',
              style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.lato(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: blackColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontSize: 13,
              color: greyColor,
            ),
          ),
        ],
      ),
    );
  }
}