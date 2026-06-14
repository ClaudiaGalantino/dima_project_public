import 'package:dima_project/generic/basic_empty_card_widget.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../util/screen_size_provider.dart';
import '../confirm_upgrade/confirm_upgrade_widget.dart';
import '../../models/phone_plan_model.dart';
import 'upgrade_choices_provider.dart';

class UpgradeChoicesWidget extends StatefulWidget {
  final String userPlanId;
  UpgradeChoicesWidget({Key? key, this.userPlanId = ''}) : super(key: key);

  @override
  _UpgradeChoicesWidgetState createState() => _UpgradeChoicesWidgetState();
}

class _UpgradeChoicesWidgetState extends State<UpgradeChoicesWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UpgradeChoicesProvider>(context, listen: false)
          .fetchPlans(widget.userPlanId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BasicEmptyCardWidget(title: '', body: PlanCarouselWidget());
  }
}

class PlanCarouselWidget extends StatefulWidget {
  @override
  _PlanCarouselWidgetState createState() => _PlanCarouselWidgetState();
}

class _PlanCarouselWidgetState extends State<PlanCarouselWidget> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentIndex = 0;

  void _nextPlan(List<PhonePlan> plans) {
    if (_currentIndex < plans.length - 1) {
      setState(() {
        _currentIndex++;
        _pageController.animateToPage(
          _currentIndex,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _previousPlan() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _pageController.animateToPage(
          _currentIndex,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenSizeProvider screenSizeProvider =
        Provider.of<ScreenSizeProvider>(context);
    var provider = Provider.of<UpgradeChoicesProvider>(context);

    return Column(
      children: [
        SizedBox(height: 20),
        Text(
          "Select your new plan",
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F9BB7),
          ),
          textAlign: TextAlign.left,
        ),
        SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 25),
          child: SizedBox(
            height: screenSizeProvider.width < 1200
                ? screenSizeProvider.width * 0.9
                : screenSizeProvider.width * 0.2,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: provider.plans.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _buildPlanCard(provider.plans[index]);
                  },
                ),
                Positioned(
                  left: 10,
                  child: IconButton(
                    onPressed: _previousPlan,
                    icon: Icon(Icons.arrow_back_ios,
                        color: Color(0xFF0F9BB7), size: 32),
                  ),
                ),
                Positioned(
                  right: 10,
                  child: IconButton(
                    onPressed: () => _nextPlan(provider.plans),
                    icon: Icon(Icons.arrow_forward_ios,
                        color: Color(0xFF0F9BB7), size: 32),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(22.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NewTicketWidget()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF0F9BB7),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Want more? Ask for help!",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(PhonePlan plan) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      child: Container(
        width: 270,
        height: 350,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
          border: Border.all(color: Color(0xFF0F9BB7), width: 2),
        ),
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              plan.name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F9BB7),
              ),
            ),
            SizedBox(height: 15),
            _buildPlanDetail(Icons.data_usage, "${plan.gb} GB"),
            _buildPlanDetail(Icons.phone, "${plan.minutes} Minuti"),
            _buildPlanDetail(Icons.message, "${plan.sms} SMS"),
            SizedBox(height: 15),
            Text(
              "€${plan.price.toStringAsFixed(2)}/mese",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F9BB7),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PlanSummaryWidget(selectedPlan: plan),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF0F9BB7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Upgrade",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPlanDetail(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Color(0xFF0F9BB7), size: 22),
        SizedBox(width: 8),
        Text(text, style: TextStyle(fontSize: 18, color: Color(0xFF0F9BB7))),
      ],
    );
  }
}
