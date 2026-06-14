import 'package:dima_project/upgrade/confirm_upgrade/confirm_upgrade_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../util/screen_size_provider.dart';
import '../../models/phone_plan_model.dart';

class PlanSummaryWidget extends StatefulWidget {
  final PhonePlan selectedPlan;

  PlanSummaryWidget({Key? key, required this.selectedPlan}) : super(key: key);

  @override
  _PlanSummaryWidgetState createState() => _PlanSummaryWidgetState();
}

class _PlanSummaryWidgetState extends State<PlanSummaryWidget> {
  bool _acceptTerms = false;

  // Random additional details for the demo
  final Map<String, List<String>> additionalFeatures = {
    "Basic": ["Hotspot up to 5GB", "EU Roaming included", "Free support app"],
    "Standard": [
      "Unlimited hotspot",
      "EU Roaming included",
      "Free support app",
      "SD streaming quality"
    ],
    "Premium": [
      "Unlimited hotspot",
      "EU and USA Roaming included",
      "Premium support app",
      "HD streaming quality",
      "1 additional number"
    ],
    "Unlimited": [
      "Unlimited hotspot",
      "Worldwide Roaming included",
      "Premium support app",
      "4K streaming quality",
      "2 additional numbers",
      "24/7 priority assistance"
    ],
  };

  @override
  Widget build(BuildContext context) {
    Provider.of<ScreenSizeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(""),
        backgroundColor: Color(0xFF0F9BB7),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 25),
              _buildPlanOverview(),
              SizedBox(height: 25),
              _buildPlanDetails(),
              SizedBox(height: 25),
              _buildAdditionalFeatures(),
              SizedBox(height: 25),
              _buildPriceDetails(),
              SizedBox(height: 25),
              _buildTermsAndConditions(),
              SizedBox(height: 25),
              _buildConfirmButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Summary",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F9BB7),
          ),
        ),
        SizedBox(height: 10),
        Text(
          "You have selected the ${widget.selectedPlan.name} plan",
          style: TextStyle(
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanOverview() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
        border: Border.all(color: Color(0xFF0F9BB7), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "${widget.selectedPlan.name} Plan",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F9BB7),
            ),
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildFeatureColumn(
                  Icons.data_usage, "${widget.selectedPlan.gb} GB", "Data"),
              _buildFeatureColumn(
                  Icons.phone, "${widget.selectedPlan.minutes}", "Minutes"),
              _buildFeatureColumn(
                  Icons.message, "${widget.selectedPlan.sms}", "SMS"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Color(0xFF0F9BB7), size: 32),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F9BB7),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Plan details",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F9BB7),
          ),
        ),
        SizedBox(height: 10),
        _buildDetailItem(
            "Maximum speed",
            "Up to ${widget.selectedPlan.name == "Basic" ? "100 Mbps" : widget.selectedPlan.name == "Standard" ? "300 Mbps" : "1 Gbps"}"),
        _buildDetailItem("Contract duration", "Monthly renewable"),
        _buildDetailItem("Activation fee",
            widget.selectedPlan.name == "Basic" ? "€10.00" : "Free"),
        _buildDetailItem("Activation date", "Within 24 hours"),
        _buildDetailItem("Technology",
            "5G ${widget.selectedPlan.name == "Basic" ? "where available" : "included"}"),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalFeatures() {
    List<String> features = additionalFeatures[widget.selectedPlan.name] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Included features",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F9BB7),
          ),
        ),
        SizedBox(height: 10),
        ...features
            .map((feature) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle,
                          color: Color(0xFF0F9BB7), size: 20),
                      SizedBox(width: 10),
                      Text(
                        feature,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ],
    );
  }

  Widget _buildPriceDetails() {
    double activationFee = widget.selectedPlan.name == "Basic" ? 10.00 : 0.00;
    int monthlyPrice = widget.selectedPlan.price;
    double firstMonthTotal = activationFee + monthlyPrice;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
        border: Border.all(color: Color(0xFF0F9BB7), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Monthly price",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              Text(
                "€${monthlyPrice.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Activation fee",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              Text(
                "€${activationFee.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Divider(thickness: 1),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "First month total",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F9BB7),
                ),
              ),
              Text(
                "€${firstMonthTotal.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F9BB7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTermsAndConditions() {
    return Row(
      children: [
        Checkbox(
          value: _acceptTerms,
          onChanged: (value) {
            setState(() {
              _acceptTerms = value ?? false;
            });
          },
          activeColor: Color(0xFF0F9BB7),
        ),
        Expanded(
          child: Text(
            "I accept the terms and conditions of the service and declare that I have read the privacy policy",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    ConfirmUpgradeProvider confirmUpgradeProvider =
        Provider.of<ConfirmUpgradeProvider>(context);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _acceptTerms
            ? () {
                // Plan confirmation logic
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text("Plan confirmed!"),
                    content: Text(
                        "Your ${widget.selectedPlan.name} plan is successfully confirmed."),
                    actions: [
                      TextButton(
                        onPressed: () {
                          confirmUpgradeProvider
                              .sendPlanChangeRequest(widget.selectedPlan.name);

                          Navigator.of(context).pushReplacementNamed("/");
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Color(0xFF0F9BB7),
                        ),
                        child: Text("OK"),
                      ),
                    ],
                  ),
                );
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF0F9BB7),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          disabledBackgroundColor: Colors.grey.shade400,
        ),
        child: Text(
          "Confirm Upgrade",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
