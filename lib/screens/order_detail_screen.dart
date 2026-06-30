import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    required this.orderData,
  });

  // Update order status
  Future<void> _updateStatus(
      BuildContext context,
      String newStatus,
      ) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': newStatus});

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Order marked as $newStatus!',
              style: GoogleFonts.lato(
                  color: whiteColor),
            ),
            backgroundColor: blackColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(10),
              side: const BorderSide(
                  color: goldColor),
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
              'Failed to update status!',
              style: GoogleFonts.lato(
                  color: whiteColor),
            ),
            backgroundColor: redColor,
          ),
        );
      }
    }
  }

  // Confirm payment → moves to Pending
  Future<void> _confirmPayment(
      BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'paymentStatus': 'Confirmed',
        'status': 'Pending',
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Payment confirmed! Order is now Pending.',
              style: GoogleFonts.lato(
                  color: whiteColor),
            ),
            backgroundColor: greenColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Failed to confirm payment!',
              style: GoogleFonts.lato(
                  color: whiteColor),
            ),
            backgroundColor: redColor,
          ),
        );
      }
    }
  }

  void _showConfirmDialog(
      BuildContext context,
      String title,
      String message,
      VoidCallback onConfirm,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          title,
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: blackColor,
          ),
        ),
        content: Text(
          message,
          style:
          GoogleFonts.lato(color: greyColor),
        ),
        actions: [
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
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: blackColor,
              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Confirm',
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

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final shortId =
    orderId.substring(0, 6).toUpperCase();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .snapshots(),
      builder: (context, snapshot) {

        final data = snapshot.hasData &&
            snapshot.data!.exists
            ? snapshot.data!.data()
        as Map<String, dynamic>
            : orderData;

        final status =
            data['status'] ?? 'Payment Pending';
        final paymentStatus =
            data['paymentStatus'] ??
                'Awaiting Confirmation';

        Color statusColor = Colors.red;
        if (status == 'Pending') {
          statusColor = Colors.orange;
        } else if (status == 'Preparing') {
          statusColor = Colors.blue;
        } else if (status == 'Delivered') {
          statusColor = greenColor;
        }

        String timeStr = '';
        String dateStr = '';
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
          timeStr = '$hour:$minute $ampm';
          dateStr =
          '${dt.day} ${_monthName(dt.month)} ${dt.year}';
        }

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
              'ORDER #$shortId',
              style: GoogleFonts.playfairDisplay(
                color: goldColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1,
              ),
            ),
            centerTitle: true,
            actions: [
              Container(
                margin: const EdgeInsets.only(
                    right: 12,
                    top: 12,
                    bottom: 12),
                padding:
                const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4),
                decoration: BoxDecoration(
                  color:
                  statusColor.withOpacity(0.2),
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
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                // ORDER PROGRESS INDICATOR
                _OrderProgressBar(
                    status: status),

                const SizedBox(height: 16),

                // SECTION 1 — Order Info
                _SectionCard(
                  icon: Icons.receipt_long,
                  title: 'Order Information',
                  child: Column(
                    children: [
                      _InfoRow(
                          label: 'Order ID',
                          value: '#$shortId'),
                      _InfoRow(
                        label: 'Date',
                        value: dateStr.isEmpty
                            ? 'N/A'
                            : dateStr,
                      ),
                      _InfoRow(
                        label: 'Time',
                        value: timeStr.isEmpty
                            ? 'N/A'
                            : timeStr,
                      ),
                      _InfoRow(
                        label: 'Type',
                        value:
                        data['deliveryType'] ??
                            'Pickup',
                        valueIcon:
                        data['deliveryType'] ==
                            'Delivery'
                            ? Icons
                            .delivery_dining
                            : Icons
                            .store_mall_directory,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // SECTION 2 — Customer
                _SectionCard(
                  icon: Icons.person_outline,
                  title: 'Customer',
                  child: Column(
                    children: [
                      _InfoRow(
                        label: 'Name',
                        value:
                        data['customerName'] ??
                            'N/A',
                      ),
                      _InfoRow(
                        label: 'Phone',
                        value:
                        data['customerPhone'] ??
                            'N/A',
                      ),
                      if (data['deliveryType'] ==
                          'Delivery' &&
                          data['deliveryAddress'] !=
                              null)
                        _InfoRow(
                          label: 'Address',
                          value: data[
                          'deliveryAddress'],
                        ),
                      if (data['customerPhone'] !=
                          null)
                        Padding(
                          padding:
                          const EdgeInsets
                              .only(top: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child:
                            OutlinedButton.icon(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(
                                      text: data[
                                      'customerPhone']),
                                );
                                ScaffoldMessenger
                                    .of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Phone number copied!',
                                      style: GoogleFonts
                                          .lato(
                                          color:
                                          whiteColor),
                                    ),
                                    backgroundColor:
                                    blackColor,
                                    behavior:
                                    SnackBarBehavior
                                        .floating,
                                  ),
                                );
                              },
                              icon: const Icon(
                                  Icons.phone,
                                  color: goldColor,
                                  size: 18),
                              label: Text(
                                'Copy Phone Number',
                                style:
                                GoogleFonts.lato(
                                  color: goldColor,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton
                                  .styleFrom(
                                side: const BorderSide(
                                    color: goldColor),
                                shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
// SECTION 3 — Items
                _SectionCard(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Items Ordered',
                  child: Column(
                    children: [
                      if (data['items'] != null)
                        ...(data['items'] as List)
                            .map((item) {
                          final itemMap = item
                          as Map<String,
                              dynamic>;
                          return Padding(
                            padding:
                            const EdgeInsets
                                .only(
                                bottom: 8),
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,
                              children: [
                                Text(
                                  '${itemMap['qty']}x ${itemMap['name']}',
                                  style:
                                  GoogleFonts
                                      .lato(
                                    fontSize: 14,
                                    color:
                                    blackColor,
                                  ),
                                ),
                                Text(
                                  'Rs. ${itemMap['price']}',
                                  style:
                                  GoogleFonts
                                      .lato(
                                    fontSize: 14,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                    color:
                                    blackColor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        })
                      else
                        Text(
                          data['itemsSummary'] ??
                              'No items',
                          style: GoogleFonts.lato(
                              color: greyColor),
                        ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style:
                            GoogleFonts.lato(
                              fontSize: 15,
                              fontWeight:
                              FontWeight.bold,
                              color: blackColor,
                            ),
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

                const SizedBox(height: 12),

                // SECTION 4 — Special Instructions
                if (data['specialInstructions'] !=
                    null &&
                    data['specialInstructions']
                        .toString()
                        .isNotEmpty) ...[
                  _SectionCard(
                    icon: Icons.notes,
                    title: 'Special Request',
                    child: Text(
                      data['specialInstructions'],
                      style: GoogleFonts.lato(
                        fontSize: 14,
                        color: blackColor,
                        fontStyle:
                        FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // SECTION 5 — Payment Info
                _SectionCard(
                  icon: Icons.payment,
                  title: 'Payment',
                  child: Column(
                    children: [
                      _InfoRow(
                        label: 'Amount',
                        value:
                        'Rs. ${data['totalPrice'] ?? 0}',
                      ),
                      _InfoRow(
                        label: 'Method',
                        value:
                        data['paymentMethod'] ??
                            'EasyPaisa',
                      ),
                      _InfoRow(
                        label: 'Status',
                        value: paymentStatus,
                        valueColor:
                        paymentStatus ==
                            'Confirmed'
                            ? greenColor
                            : Colors.red,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // SECTION 6 — Action Section
                _ActionSection(
                  status: status,
                  paymentStatus: paymentStatus,
                  statusColor: statusColor,
                  onConfirmPayment: () =>
                      _showConfirmDialog(
                        context,
                        'Confirm Payment?',
                        'Have you verified the payment on EasyPaisa/JazzCash?\n\nThis will move the order to Pending status.',
                            () => _confirmPayment(context),
                      ),
                  onUpdateStatus: (newStatus) =>
                      _showConfirmDialog(
                        context,
                        'Update Status',
                        'Mark this order as $newStatus?',
                            () => _updateStatus(
                            context, newStatus),
                      ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}
// Order progress bar widget
class _OrderProgressBar extends StatelessWidget {
  final String status;

  const _OrderProgressBar({required this.status});

  @override
  Widget build(BuildContext context) {
    // Steps in order
    final steps = [
      'Payment\nPending',
      'Pending',
      'Preparing',
      'Delivered',
    ];

    int currentStep = 0;
    if (status == 'Pending') currentStep = 1;
    if (status == 'Preparing') currentStep = 2;
    if (status == 'Delivered') currentStep = 3;

    return Container(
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
      child: Row(
        children: List.generate(steps.length,
                (index) {
              final isCompleted = index < currentStep;
              final isCurrent = index == currentStep;

              Color stepColor = greyColor
                  .withOpacity(0.3);
              if (isCompleted) stepColor = greenColor;
              if (isCurrent) stepColor = goldColor;

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: stepColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCompleted
                                  ? Icons.check
                                  : isCurrent
                                  ? Icons.circle
                                  : Icons
                                  .radio_button_unchecked,
                              color: whiteColor,
                              size: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            steps[index],
                            textAlign:
                            TextAlign.center,
                            style: GoogleFonts.lato(
                              fontSize: 9,
                              color: isCurrent
                                  ? goldColor
                                  : isCompleted
                                  ? greenColor
                                  : greyColor,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets
                              .only(bottom: 20),
                          color: index < currentStep
                              ? greenColor
                              : greyColor
                              .withOpacity(0.3),
                        ),
                      ),
                  ],
                ),
              );
            }),
      ),
    );
  }
}

// Action section
class _ActionSection extends StatelessWidget {
  final String status;
  final String paymentStatus;
  final Color statusColor;
  final VoidCallback onConfirmPayment;
  final Function(String) onUpdateStatus;

  const _ActionSection({
    required this.status,
    required this.paymentStatus,
    required this.statusColor,
    required this.onConfirmPayment,
    required this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              const Icon(Icons.info_outline,
                  color: goldColor, size: 18),
              const SizedBox(width: 8),
              Text(
                'Current Status: ',
                style: GoogleFonts.lato(
                    fontSize: 14, color: greyColor),
              ),
              Text(
                status,
                style: GoogleFonts.lato(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // STEP 1: Payment Pending
          if (status == 'Payment Pending') ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                Colors.red.withOpacity(0.08),
                borderRadius:
                BorderRadius.circular(8),
                border: Border.all(
                    color: Colors.red
                        .withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(
                      Icons.info_outline,
                      color: Colors.red,
                      size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Check your EasyPaisa/JazzCash account to verify this payment before confirming.',
                      style: GoogleFonts.lato(
                        fontSize: 12,
                        color: Colors.red,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: onConfirmPayment,
                icon: const Icon(
                    Icons.check_circle,
                    color: whiteColor,
                    size: 20),
                label: Text(
                  'Confirm Payment Received',
                  style: GoogleFonts.lato(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: whiteColor,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: greenColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ]

          // STEP 2: Pending → Start Preparing
          else if (status == 'Pending') ...[
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () =>
                    onUpdateStatus('Preparing'),
                icon: const Icon(Icons.play_arrow,
                    color: goldColor),
                label: Text(
                  'Start Preparing',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: goldColor,
                    letterSpacing: 1,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blackColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ]

          // STEP 3: Preparing → Mark Delivered
          else if (status == 'Preparing') ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      onUpdateStatus('Delivered'),
                  icon: const Icon(
                      Icons.check_circle,
                      color: whiteColor),
                  label: Text(
                    'Mark as Delivered',
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: whiteColor,
                      letterSpacing: 1,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: greenColor,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ]

            // STEP 4: Delivered — Complete
            else if (status == 'Delivered') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: greenColor.withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(12),
                    border: Border.all(
                        color:
                        greenColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle,
                          color: greenColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Order Completed Successfully',
                        style: GoogleFonts.lato(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: greenColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

        ],
      ),
    );
  }
}

// Section card
class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                  color: goldColor, size: 18),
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
          const Divider(height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
// Info row
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final IconData? valueIcon;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.lato(
                fontSize: 13, color: greyColor),
          ),
          Row(
            children: [
              if (valueIcon != null) ...[
                Icon(valueIcon,
                    size: 14,
                    color: valueColor ?? blackColor),
                const SizedBox(width: 4),
              ],
              Text(
                value,
                style: GoogleFonts.lato(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? blackColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}