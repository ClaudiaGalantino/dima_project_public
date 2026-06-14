import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/recharge/recharge_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../util/screen_size_provider.dart';

class BalanceWidget extends StatefulWidget {
  @override
  _BalanceWidgetState createState() => _BalanceWidgetState();
}

class _BalanceWidgetState extends State<BalanceWidget> {
  String _selectedAmount = "Select Amount";

  void _showAmountSelection(ScreenSizeProvider screenSize) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Choose an amount",
                style: TextStyle(
                    fontSize: screenSize.width > 1200
                        ? screenSize.width * 0.021
                        : screenSize.textSmall,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...["€5", "€10", "€20", "€50"].map(
                (amount) => ListTile(
                  title: Text(amount,
                      style: TextStyle(
                          fontSize: screenSize.width > 1200
                              ? screenSize.width * 0.021
                              : screenSize.textSmall)),
                  onTap: () {
                    setState(() {
                      _selectedAmount = amount;
                    });
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screenSize = Provider.of<ScreenSizeProvider>(context);
    final textSize = screenSize.width > 1200
        ? screenSize.width * 0.011
        : screenSize.textSmall;
    final homeProvider = Provider.of<HomeProvider>(context);

    bool isRechargeEnabled = _selectedAmount != "Select Amount";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.primary, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Balance: €${homeProvider.user!.balance}.00",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: textSize,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  "Next bill: 10/09/2025",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: textSize,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          screenSize.width > 1200
              ? GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 5,
                  ),
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    final amount = ["€5", "€10", "€20", "€50"][index];
                    return Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onPrimary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: theme.colorScheme.primary, width: 1),
                      ),
                      child: Card(
                        color: theme.colorScheme.onPrimary,
                        elevation: 0,
                        child: ListTile(
                          textColor: theme.colorScheme.tertiary,
                          title: Text(
                            amount,
                            style: TextStyle(
                                fontSize: textSize,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    RechargeWidget(amount: amount),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                )
              : Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: ElevatedButton(
                        onPressed: () => _showAmountSelection(screenSize),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _selectedAmount,
                          style: TextStyle(
                              fontSize: textSize,
                              color: theme.colorScheme.onPrimary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: ElevatedButton.icon(
                        onPressed: isRechargeEnabled
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        RechargeWidget(amount: _selectedAmount),
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.secondary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          disabledBackgroundColor: Colors.grey,
                        ),
                        icon: const Icon(Icons.payment, color: Colors.white),
                        label: Text(
                          "Recharge",
                          style: TextStyle(
                              fontSize: textSize, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
