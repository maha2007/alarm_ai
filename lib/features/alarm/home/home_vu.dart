import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'home_vm.dart';

class HomeVu extends StatelessWidget {
  final HomeVm viewModel;
  
  const HomeVu({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  // SET ALARM Button at top
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              offset: const Offset(0, 4),
                              blurRadius: 12,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: viewModel.onSetAlarmPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 60,
                              vertical: 20,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                              side: BorderSide(
                                color: AppTheme.primaryGreen,
                                width: 2,
                              ),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'SET ALARM',
                            style: TextStyle(
                              color: AppTheme.primaryGreen,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Clock Image
                  Positioned(
                    right: 0,
                    bottom: screenSize.height * 0.1,
                    width: screenSize.width * 0.9,
                    height: screenSize.height * 0.6,
                    child: Image.asset(
                      'assets/images/alarm_clock.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                ],
              ),
            ),
            // Bottom Navigation Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  GestureDetector(
                    onTap: () {
                      // Already on home screen
                    },
                    child: Icon(Icons.access_time, color: AppTheme.primaryGreen),
                  ),
                  GestureDetector(
                    onTap: viewModel.onAlarmListPressed,
                    child: Icon(Icons.calendar_today, color: AppTheme.inactiveGrey),
                  ),
                  GestureDetector(
                    onTap: viewModel.onSettingsPressed,
                    child: Icon(Icons.settings, color: AppTheme.inactiveGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 