# Beta Testing Guide

## Overview

Comprehensive beta testing strategy for the Guided app across iOS (TestFlight), Android (Google Play Console), and collecting actionable feedback to ensure a successful launch.

**Beta Testing Timeline:**
- Week 1: Internal testing (team only)
- Week 2-3: Closed beta (50-100 users)
- Week 4-6: Open beta (500+ users)
- Week 7: Bug fixes and polish
- Week 8: Production release

---

## 1. TestFlight Setup (iOS)

### App Store Connect Configuration

1. **Create App in App Store Connect:**
   - Log in to [App Store Connect](https://appstoreconnect.apple.com)
   - Click "My Apps" → "+" → "New App"
   - Fill in basic information:
     - Platform: iOS
     - Name: Guided
     - Primary Language: English (U.S.)
     - Bundle ID: com.guided.app
     - SKU: guided-ios-app

2. **Add Build to TestFlight:**
   ```bash
   # Build and archive
   flutter build ios --release \
     --obfuscate \
     --split-debug-info=./build/ios/symbols
   
   # Open Xcode
   open ios/Runner.xcworkspace
   
   # Archive: Product → Archive
   # Upload: Window → Organizer → Distribute App
   ```

3. **Configure TestFlight Information:**
   - Go to TestFlight tab
   - Select build
   - Add "What to Test" notes for testers
   - Add beta app description
   - Add feedback email
   - Configure automatic build distribution

### Internal Testing Group

Create internal testing group for immediate access (no review required):

1. In App Store Connect → TestFlight → Internal Testing
2. Click "+" to create group
3. Group Name: "Guided Internal Team"
4. Add team members by email (up to 100)
5. Enable automatic build distribution
6. Testers can install immediately after upload

**Internal Testing Checklist:**
- [ ] Core functionality works
- [ ] No critical crashes
- [ ] Authentication flows
- [ ] Lesson playback
- [ ] Attention monitoring
- [ ] Payment processing
- [ ] Offline mode
- [ ] Performance acceptable

### External Testing Group (Closed Beta)

External testing requires App Review (24-48 hours):

1. In App Store Connect → TestFlight → External Testing
2. Click "+" to create group
3. Group Name: "Guided Closed Beta"
4. Add public link or invite testers by email
5. Maximum 10,000 testers
6. Submit for Beta App Review

**Beta App Review Submission:**
- Provide demo account credentials
- Explain features requiring camera access
- Describe attention monitoring privacy
- Include export compliance information

### TestFlight Feedback Collection

```swift
// Enable in-app feedback (iOS 14+)
import StoreKit

// Request review at appropriate times
if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
    SKStoreReviewController.requestReview(in: scene)
}
```

Monitor feedback in App Store Connect → TestFlight → Feedback section.

---

## 2. Google Play Console Beta Testing

### Play Console Configuration

1. **Create App in Play Console:**
   - Log in to [Google Play Console](https://play.google.com/console)
   - Create app
   - App name: Guided
   - Default language: English (United States)
   - App or game: App
   - Free or paid: Free

2. **Upload Build to Internal Testing:**
   ```bash
   # Build App Bundle
   flutter build appbundle --release \
     --obfuscate \
     --split-debug-info=./build/app/outputs/symbols
   
   # Upload to Play Console
   # Navigate to: Release → Testing → Internal Testing → Create Release
   ```

3. **Configure Release:**
   - Release name: "v1.0.0 Beta 1"
   - Release notes (for testers)
   - Upload AAB file
   - Review warnings (if any)
   - Save and review

### Internal Testing Track

For immediate testing with internal team (up to 100 testers):

1. Play Console → Release → Testing → Internal Testing
2. Create internal testing group
3. Add tester email addresses
4. Share opt-in link with testers
5. Testers join via link, then download from Play Store

**Internal Testing Link:**
```
https://play.google.com/apps/internaltest/[base64-encoded-string]
```

### Closed Testing Track

For controlled beta with larger audience (unlimited testers):

1. Play Console → Release → Testing → Closed Testing
2. Create new track (e.g., "Beta")
3. Create release with AAB
4. Add countries/regions
5. Create tester list or use email list
6. Share opt-in link

**Closed Testing Options:**
- Email list (up to 100,000 emails)
- Google Groups
- Public link with maximum testers limit

### Open Testing Track (Public Beta)

For public beta testing (unlimited testers):

1. Play Console → Release → Testing → Open Testing
2. Create release
3. Add countries/regions
4. Set maximum testers (optional)
5. Publish release
6. Share Play Store link

**Open Testing Link:**
```
https://play.google.com/apps/testing/com.guided.app
```

### Pre-Launch Report

Automatic testing on ~20 devices before release:

1. Play Console → Release → Pre-launch report
2. Review results:
   - Crashes
   - Performance issues
   - Accessibility issues
   - Security vulnerabilities
3. Fix critical issues before promoting to production

---

## 3. Feedback Collection

### In-App Feedback Button

```dart
// lib/features/feedback/feedback_button.dart
import 'package:flutter/material.dart';

class FeedbackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Colors.orange,
      child: Icon(Icons.feedback),
      onPressed: () => _showFeedbackDialog(context),
      tooltip: 'Send Feedback',
    );
  }
  
  void _showFeedbackDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => FeedbackForm(),
    );
  }
}

// lib/features/feedback/feedback_form.dart
class FeedbackForm extends StatefulWidget {
  @override
  State<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<FeedbackForm> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  FeedbackType _selectedType = FeedbackType.bug;
  bool _includeScreenshot = false;
  bool _includeDeviceInfo = true;
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send Feedback',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            // Feedback type
            DropdownButtonFormField<FeedbackType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: 'Feedback Type',
                border: OutlineInputBorder(),
              ),
              items: FeedbackType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.displayName),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedType = value!);
              },
            ),
            SizedBox(height: 16),
            
            // Feedback text
            TextFormField(
              controller: _feedbackController,
              decoration: InputDecoration(
                labelText: 'Your Feedback',
                hintText: 'Tell us what you think...',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your feedback';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            
            // Options
            CheckboxListTile(
              title: Text('Include screenshot'),
              value: _includeScreenshot,
              onChanged: (value) {
                setState(() => _includeScreenshot = value!);
              },
            ),
            CheckboxListTile(
              title: Text('Include device information'),
              subtitle: Text('Helps us diagnose issues'),
              value: _includeDeviceInfo,
              onChanged: (value) {
                setState(() => _includeDeviceInfo = value!);
              },
            ),
            SizedBox(height: 16),
            
            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitFeedback,
                child: Text('Submit Feedback'),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
    
    try {
      final feedback = FeedbackData(
        type: _selectedType,
        message: _feedbackController.text,
        userId: await _getUserId(),
        appVersion: await _getAppVersion(),
        deviceInfo: _includeDeviceInfo ? await _getDeviceInfo() : null,
        screenshot: _includeScreenshot ? await _captureScreenshot() : null,
        timestamp: DateTime.now(),
      );
      
      await FeedbackRepository().submitFeedback(feedback);
      
      // Close loading and form
      Navigator.of(context).pop(); // Loading
      Navigator.of(context).pop(); // Form
      
      // Show success
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Thank you for your feedback!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Close loading
      Navigator.of(context).pop();
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit feedback. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  Future<String> _getUserId() async {
    // Get current user ID
    return 'user_id_here';
  }
  
  Future<String> _getAppVersion() async {
    // Get app version from package_info
    return '1.0.0';
  }
  
  Future<Map<String, dynamic>> _getDeviceInfo() async {
    // Collect device information
    return {
      'os': Platform.operatingSystem,
      'version': Platform.operatingSystemVersion,
      'locale': Platform.localeName,
    };
  }
  
  Future<String?> _captureScreenshot() async {
    // Capture screenshot (implementation depends on your setup)
    return null;
  }
  
  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
}

enum FeedbackType {
  bug,
  feature,
  improvement,
  question,
  other;
  
  String get displayName {
    switch (this) {
      case FeedbackType.bug:
        return 'Bug Report';
      case FeedbackType.feature:
        return 'Feature Request';
      case FeedbackType.improvement:
        return 'Improvement Suggestion';
      case FeedbackType.question:
        return 'Question';
      case FeedbackType.other:
        return 'Other';
    }
  }
}
```

### Feedback Storage & Management

```dart
// lib/data/repositories/feedback_repository.dart
class FeedbackRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  Future<void> submitFeedback(FeedbackData feedback) async {
    await _firestore.collection('feedback').add(feedback.toJson());
    
    // Also log to Analytics
    await AnalyticsEvents.logFeedbackSubmitted(
      type: feedback.type.name,
      hasScreenshot: feedback.screenshot != null,
    );
  }
  
  // Admin: Fetch feedback for review
  Stream<List<FeedbackData>> streamFeedback({
    FeedbackType? type,
    FeedbackStatus? status,
  }) {
    Query query = _firestore.collection('feedback')
        .orderBy('timestamp', descending: true);
    
    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }
    
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    
    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => FeedbackData.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
```

### Post-Session Survey

```dart
// Show survey after completing 3 lessons
class PostSessionSurvey extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('How was your experience?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Rate your learning session:'),
          SizedBox(height: 16),
          RatingBar.builder(
            initialRating: 0,
            minRating: 1,
            maxRating: 5,
            itemCount: 5,
            itemBuilder: (context, _) => Icon(
              Icons.star,
              color: Colors.amber,
            ),
            onRatingUpdate: (rating) {
              // Store rating
            },
          ),
          SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              hintText: 'Any additional comments? (optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Skip'),
        ),
        ElevatedButton(
          onPressed: () {
            // Submit survey
            Navigator.pop(context);
          },
          child: Text('Submit'),
        ),
      ],
    );
  }
}
```

---

## 4. Beta Testing Plan

### Week 1: Internal Testing

**Participants:** 10-20 team members

**Focus Areas:**
- Critical bugs
- Core functionality
- Authentication
- Lesson playback
- Attention monitoring
- Payment flows

**Success Criteria:**
- Zero critical crashes
- All core features functional
- No data loss
- Acceptable performance

### Week 2-3: Closed Beta

**Participants:** 50-100 external testers

**Recruitment:**
- Email existing waitlist
- Post on social media
- Reach out to education communities
- Partner with schools/teachers

**Focus Areas:**
- User experience
- Feature usability
- Edge cases
- Different devices/OS versions
- Real-world usage patterns

**Feedback Channels:**
- In-app feedback button
- Weekly email survey
- Focus group calls (5-10 users)
- TestFlight/Play Console comments

**Success Criteria:**
- Crash-free rate > 98%
- Average rating > 4.0/5.0
- 70% completion rate for onboarding
- 50% retention after 7 days

### Week 4-6: Open Beta

**Participants:** 500-1000+ testers

**Recruitment:**
- Public beta announcement
- App Store/Play Store listing
- Social media campaign
- Press coverage
- Influencer partnerships

**Focus Areas:**
- Scalability
- Server performance
- Edge cases at scale
- Diverse user demographics
- Real-world network conditions

**Monitoring:**
- Daily crash reports
- User analytics
- Server metrics
- Support tickets
- App store ratings

**Success Criteria:**
- Crash-free rate > 99%
- Average rating > 4.2/5.0
- 80% onboarding completion
- 60% 7-day retention
- Server uptime > 99.9%

### Week 7: Bug Fixes & Polish

**Focus:**
- Fix all critical bugs
- Address major feedback themes
- Performance optimization
- UI/UX improvements
- Final testing

**Activities:**
- Daily bug triage
- Hotfix releases
- Regression testing
- Performance profiling
- Pre-launch preparation

### Week 8: Production Release

**Launch Day Activities:**
- Monitor crash reports
- Track key metrics
- Respond to reviews
- Social media engagement
- Support team ready

---

## 5. Feedback Analysis

### Quantitative Metrics

Track these metrics throughout beta:

```dart
class BetaMetrics {
  // Engagement
  int dailyActiveUsers;
  int weeklyActiveUsers;
  double sessionDuration;
  int lessonsCompleted;
  
  // Quality
  double crashFreeRate;
  double averageRating;
  int totalFeedback;
  
  // Retention
  double onboardingCompletion;
  double day1Retention;
  double day7Retention;
  double day30Retention;
  
  // Performance
  double avgAppStartup;
  double avgScreenLoad;
  double apiSuccessRate;
}
```

### Qualitative Feedback Themes

Categorize feedback into themes:

1. **Feature Requests:**
   - Most requested features
   - Priority by user segment

2. **Usability Issues:**
   - Confusing UI elements
   - Navigation problems
   - Onboarding friction

3. **Bugs:**
   - Critical (app crashes, data loss)
   - Major (feature not working)
   - Minor (UI glitches)

4. **Performance:**
   - Slow loading
   - Battery drain
   - Storage issues

### Feedback Prioritization Matrix

| Priority | Description | Action |
|----------|-------------|--------|
| P0 - Critical | App crashes, data loss, security issues | Fix immediately |
| P1 - High | Major features broken, blocking workflows | Fix before launch |
| P2 - Medium | Minor bugs, usability issues | Fix if time allows |
| P3 - Low | Nice-to-have improvements | Post-launch backlog |

---

## 6. Communication with Testers

### Welcome Email Template

```
Subject: Welcome to Guided Beta! 🎉

Hi [Name],

Thank you for joining the Guided beta program! We're excited to have you help us build the best AI-powered learning experience for students.

Getting Started:
1. Download Guided from [TestFlight/Play Store link]
2. Create your account
3. Explore the app and complete a few lessons
4. Share your feedback using the in-app feedback button

What to Test:
- Core learning experience (video lessons, quizzes)
- Attention monitoring feature
- Progress tracking
- Gamification (XP, achievements, streaks)
- Parent/Teacher features (if applicable)

How to Provide Feedback:
- In-app: Tap the orange feedback button
- Email: beta@guided.app
- Weekly survey: [Link]

Support:
If you encounter any issues, reach out to beta-support@guided.app

Thank you for helping us improve Guided!

The Guided Team
```

### Weekly Update Email

```
Subject: Guided Beta Update - Week [X]

Hi Beta Testers,

Thank you for your continued feedback! Here's what's new this week:

New Features:
- [Feature 1]
- [Feature 2]

Bug Fixes:
- Fixed issue with [bug description]
- Improved performance of [feature]

This Week's Focus:
Please test [specific feature] and let us know:
1. [Question 1]
2. [Question 2]

Top Feedback from Last Week:
- [Feedback theme 1]: We're working on this!
- [Feedback theme 2]: Fixed in this update
- [Feedback theme 3]: Planned for post-launch

Keep the feedback coming!

The Guided Team
```

---

## 7. Beta Testing Checklist

### Pre-Beta Launch
- [ ] App builds successfully on all platforms
- [ ] Internal testing completed
- [ ] TestFlight/Play Console configured
- [ ] Feedback collection system ready
- [ ] Beta tester recruitment started
- [ ] Support email set up (beta-support@guided.app)
- [ ] Analytics tracking enabled
- [ ] Crash reporting configured

### During Beta
- [ ] Monitor crash reports daily
- [ ] Review feedback weekly
- [ ] Send weekly updates to testers
- [ ] Conduct focus groups
- [ ] Track key metrics
- [ ] Triage and fix bugs
- [ ] Release updates regularly (weekly)

### Pre-Production Launch
- [ ] All critical bugs fixed
- [ ] Crash-free rate > 99%
- [ ] Average rating > 4.0
- [ ] Performance targets met
- [ ] Final testing completed
- [ ] App store assets ready
- [ ] Marketing materials prepared
- [ ] Support documentation complete

---

## 8. Tools & Resources

### Testing Tools
- TestFlight (iOS beta distribution)
- Google Play Console (Android beta)
- Firebase Test Lab (automated testing)
- BrowserStack (device testing)

### Feedback Tools
- In-app feedback form
- Google Forms (surveys)
- Typeform (interactive surveys)
- UserTesting (usability testing)
- Hotjar (session recording)

### Analytics Tools
- Firebase Analytics
- Mixpanel
- Amplitude
- Google Analytics

### Communication Tools
- Mailchimp (email campaigns)
- Slack (team communication)
- Discord (community)
- Intercom (customer support)

---

## Beta Testing Success Metrics

### Launch Readiness Criteria

✅ **Quality Metrics:**
- Crash-free rate ≥ 99%
- Average rating ≥ 4.0/5.0
- Zero P0 (critical) bugs
- < 5 P1 (high) bugs

✅ **Engagement Metrics:**
- Onboarding completion ≥ 70%
- Day 1 retention ≥ 50%
- Day 7 retention ≥ 40%
- Average session ≥ 10 minutes

✅ **Performance Metrics:**
- App startup < 2 seconds
- Screen load < 500ms
- API success rate > 99%
- Server uptime > 99.9%

---

## Next Steps

After beta testing:
1. Analyze all feedback
2. Fix critical and high-priority bugs
3. Prepare final production build
4. Update app store listings
5. Plan launch strategy

Refer to [Phase 9 Complete Documentation](PHASE_9_COMPLETE.md) for full deployment summary.
