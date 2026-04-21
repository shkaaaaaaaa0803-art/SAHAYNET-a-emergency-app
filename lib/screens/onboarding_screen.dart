import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

/// Onboarding Screen — 3 sliding pages with safety features
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _locationGranted = false;
  bool _isRequesting = false;

  static const List<_PageData> _pages = [
    _PageData(
      illustration: Icons.security_rounded,
      illustrationColor: Color(0xFF6366F1), // Indigo
      bgColor: Color(0xFFEEF2FF),
      title: 'Stay Protected',
      body: 'SahayNet ensures your safety with real-time alerts and advanced protection features.',
      buttonText: 'Continue',
    ),
    _PageData(
      illustration: Icons.location_on_rounded,
      illustrationColor: Color(0xFF10B981), // Emerald
      bgColor: Color(0xFFECFDF5),
      title: 'Share Your\nLocation',
      body: 'Allow us to access your location to provide immediate help during emergencies.',
      buttonText: 'Access Grant',
    ),
    _PageData(
      illustration: Icons.touch_app_rounded,
      illustrationColor: Color(0xFFF43F5E), // Rose
      bgColor: Color(0xFFFFF1F2),
      title: 'One Tap Help',
      body: 'Need help? Just one tap on the SOS button will alert your emergency contacts instantly.',
      buttonText: 'Get Started',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkInitialLocationStatus();
  }

  Future<void> _checkInitialLocationStatus() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (mounted) {
        setState(() {
          _locationGranted = permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse;
        });
      }
    } catch (e) {
      debugPrint('Error checking location status: $e');
    }
  }

  Future<void> _handleAction() async {
    // Page 2 specific logic for Location Grant
    if (_currentPage == 1 && !_locationGranted) {
      await _requestLocation();
      return;
    }

    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutQuart,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _requestLocation() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);

    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (mounted) {
        setState(() {
          _locationGranted = permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse;
          _isRequesting = false;
        });
        if (_locationGranted) {
          _handleAction(); // Move to next page if granted
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  void _completeOnboarding() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button at top right
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),

            // Sliding Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final data = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Illustration with soft background
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: data.bgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            data.illustration,
                            size: 100,
                            color: data.illustrationColor,
                          ),
                        ),
                        const SizedBox(height: 50),
                        // Title
                        Text(
                          data.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Description
                        Text(
                          data.body,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Navigation Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
              child: Column(
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage == index
                              ? _pages[index].illustrationColor
                              : Colors.grey[300],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isRequesting ? null : _handleAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pages[_currentPage].illustrationColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isRequesting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _pages[_currentPage].buttonText,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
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

class _PageData {
  final IconData illustration;
  final Color illustrationColor;
  final Color bgColor;
  final String title;
  final String body;
  final String buttonText;

  const _PageData({
    required this.illustration,
    required this.illustrationColor,
    required this.bgColor,
    required this.title,
    required this.body,
    required this.buttonText,
  });
}
