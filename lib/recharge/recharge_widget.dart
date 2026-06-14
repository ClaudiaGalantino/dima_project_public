import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../generic/basic_empty_card_widget.dart';
import 'stripe_checkout_provider.dart';

class RechargeWidget extends StatefulWidget {
  final String amount;


  RechargeWidget({Key? key, required this.amount}) : super(key: key);

  @override
  _RechargeWidgetState createState() => _RechargeWidgetState();
}

class _RechargeWidgetState extends State<RechargeWidget> {

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BasicEmptyCardWidget(
      title: "",
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Text(
              "Payment Summary",
              style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F9BB7)),
            ),
            SizedBox(height: 30),
            _buildPaymentSummary(widget.amount), // Payment summary box
            SizedBox(height: 30),
            Text("* Tax and fees included"),
            SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                  await _startCheckout(
                    context,
                    double.parse(widget.amount.substring(1)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
                    : Text("Pay now",
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),

          ],
        ),
      ),
    );
  }

  /// Function to build the payment summary box
  Widget _buildPaymentSummary(String amount) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueAccent.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment, color: Colors.blueAccent),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Recharge Amount: $amount",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blueAccent),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "By proceeding, you agree to the terms of service and privacy policy.",
                  style: TextStyle(fontSize: 14, color: Colors.blueAccent),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Please ensure that you have sufficient funds to complete this transaction.",
                  style: TextStyle(fontSize: 14, color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _startCheckout(BuildContext context, double amount) async {
    setState(() => isLoading = true);

    try {
      final stripeProvider =
      Provider.of<StripeCheckoutProvider>(context, listen: false);
      await stripeProvider.createCheckoutSession(amount);

      if (stripeProvider.checkoutUrl.isNotEmpty) {
        final url = stripeProvider.checkoutUrl;
        await _launchUrl(url);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create checkout session.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }


  // Extract URL launching
  Future<void> _launchUrl(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}
