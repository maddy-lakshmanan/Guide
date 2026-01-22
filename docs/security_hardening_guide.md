# Security Hardening Guide

## Overview

This guide covers security best practices for the Guided app to protect user data, prevent unauthorized access, and ensure compliance with privacy regulations.

**Security Priorities:**
1. Protect user privacy (especially children's data - COPPA compliance)
2. Secure API communications
3. Protect sensitive data at rest
4. Prevent unauthorized access
5. Secure third-party integrations

---

## 1. Network Security

### SSL Certificate Pinning

Prevent man-in-the-middle attacks by pinning SSL certificates.

#### Implementation with http_certificate_pinning

```yaml
# pubspec.yaml
dependencies:
  http_certificate_pinning: ^2.0.0
```

```dart
// lib/core/network/certificate_pinning.dart
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

class SecureHttpClient {
  static Future<HttpCertificatePinning> createClient() async {
    List<String> allowedSHAFingerprints = [
      // Production API server certificate
      'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      // Backup certificate
      'sha256/BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
      // Firebase certificates
      'sha256/CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC=',
    ];
    
    return HttpCertificatePinning.build(
      baseUrl: EnvironmentConfig.current.apiBaseUrl,
      allowedSHAFingerprints: allowedSHAFingerprints,
      timeout: 60,
    );
  }
}

// Get SHA256 fingerprint of a certificate
// openssl s_client -servername api.guided.app -connect api.guided.app:443 < /dev/null | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64
```

#### Android Network Security Configuration

```xml
<!-- android/app/src/main/res/xml/network_security_config.xml -->
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <!-- Disable cleartext (HTTP) traffic -->
    <base-config cleartextTrafficPermitted="false">
        <trust-anchors>
            <!-- Trust system certificates -->
            <certificates src="system" />
        </trust-anchors>
    </base-config>
    
    <!-- Pin certificates for production API -->
    <domain-config cleartextTrafficPermitted="false">
        <domain includeSubdomains="true">api.guided.app</domain>
        <pin-set expiration="2027-01-01">
            <pin digest="SHA-256">AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=</pin>
            <pin digest="SHA-256">BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=</pin>
        </pin-set>
    </domain-config>
    
    <!-- Firebase domains -->
    <domain-config cleartextTrafficPermitted="false">
        <domain includeSubdomains="true">firebaseio.com</domain>
        <domain includeSubdomains="true">googleapis.com</domain>
    </domain-config>
    
    <!-- Debug configuration (development only) -->
    <debug-overrides>
        <trust-anchors>
            <!-- Trust user-added certificates for debugging -->
            <certificates src="user" />
        </trust-anchors>
    </debug-overrides>
</network-security-config>
```

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<application
    android:networkSecurityConfig="@xml/network_security_config"
    ...>
```

#### iOS App Transport Security

```xml
<!-- ios/Runner/Info.plist -->
<key>NSAppTransportSecurity</key>
<dict>
    <!-- Disable arbitrary loads -->
    <key>NSAllowsArbitraryLoads</key>
    <false/>
    
    <!-- Exception for localhost (development only) -->
    <key>NSExceptionDomains</key>
    <dict>
        <key>localhost</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
        </dict>
    </dict>
</dict>
```

---

## 2. API Key Protection

### Obfuscate API Keys in Native Code

#### Android (NDK)

```kotlin
// android/app/src/main/kotlin/com/guided/app/SecureConfig.kt
package com.guided.app

object SecureConfig {
    init {
        System.loadLibrary("native-lib")
    }
    
    external fun getGoogleMapsApiKey(): String
    external fun getOpenAIApiKey(): String
}
```

```cpp
// android/app/src/main/cpp/native-lib.cpp
#include <jni.h>
#include <string>

// Simple XOR obfuscation (use more sophisticated method in production)
std::string deobfuscate(const char* obfuscated, int length, char key) {
    std::string result(obfuscated, length);
    for (int i = 0; i < length; i++) {
        result[i] ^= key;
    }
    return result;
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_guided_app_SecureConfig_getGoogleMapsApiKey(JNIEnv* env, jobject) {
    // Store obfuscated key
    const char obfuscated[] = {0x29, 0x3B, 0x4A, /* ... */};
    std::string key = deobfuscate(obfuscated, sizeof(obfuscated), 0x55);
    return env->NewStringUTF(key.c_str());
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_guided_app_SecureConfig_getOpenAIApiKey(JNIEnv* env, jobject) {
    const char obfuscated[] = {0x71, 0x6B, 0x2D, /* ... */};
    std::string key = deobfuscate(obfuscated, sizeof(obfuscated), 0x55);
    return env->NewStringUTF(key.c_str());
}
```

```gradle
// android/app/build.gradle
android {
    defaultConfig {
        externalNativeBuild {
            cmake {
                cppFlags '-std=c++17'
            }
        }
    }
    
    externalNativeBuild {
        cmake {
            path 'src/main/cpp/CMakeLists.txt'
        }
    }
}
```

#### iOS (Keychain)

```swift
// ios/Runner/SecureConfig.swift
import Foundation
import Security

class SecureConfig {
    static func getGoogleMapsApiKey() -> String {
        // Retrieve from Keychain
        return getKeychainValue(key: "GOOGLE_MAPS_API_KEY") ?? ""
    }
    
    static func getOpenAIApiKey() -> String {
        return getKeychainValue(key: "OPENAI_API_KEY") ?? ""
    }
    
    private static func getKeychainValue(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return value
    }
    
    // Call this on app first launch to store keys
    static func initializeKeys() {
        // Deobfuscate and store
        let googleKey = deobfuscate("OBFUSCATED_KEY")
        let openaiKey = deobfuscate("OBFUSCATED_KEY")
        
        saveToKeychain(key: "GOOGLE_MAPS_API_KEY", value: googleKey)
        saveToKeychain(key: "OPENAI_API_KEY", value: openaiKey)
    }
    
    private static func saveToKeychain(key: String, value: String) {
        let data = value.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary) // Delete if exists
        SecItemAdd(query as CFDictionary, nil)
    }
    
    private static func deobfuscate(_ encoded: String) -> String {
        // Implement deobfuscation logic
        return encoded // Placeholder
    }
}
```

### Environment-Based Key Management

```dart
// lib/core/config/api_keys.dart
class ApiKeys {
  static String get googleMapsApiKey {
    if (Platform.isAndroid) {
      // Call native method to get key
      const platform = MethodChannel('com.guided.app/secure_config');
      return await platform.invokeMethod('getGoogleMapsApiKey');
    } else if (Platform.isIOS) {
      // Call iOS native method
      const platform = MethodChannel('com.guided.app/secure_config');
      return await platform.invokeMethod('getGoogleMapsApiKey');
    }
    
    // Fallback to environment variable (less secure)
    return EnvironmentConfig.current.googleMapsApiKey;
  }
  
  static String get openAIApiKey {
    // Similar implementation
  }
}
```

---

## 3. Data Encryption

### Encrypt Local Storage (Hive)

```dart
// lib/core/storage/encrypted_storage.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class SecureStorage {
  static const _secureStorage = FlutterSecureStorage();
  static const _encryptionKeyName = 'hive_encryption_key';
  
  // Initialize encrypted Hive
  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Get or generate encryption key
    final encryptionKey = await _getEncryptionKey();
    
    // Open encrypted boxes
    await Hive.openBox(
      'user_data',
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
    
    await Hive.openBox(
      'lesson_progress',
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }
  
  static Future<List<int>> _getEncryptionKey() async {
    // Try to get existing key
    String? keyString = await _secureStorage.read(key: _encryptionKeyName);
    
    if (keyString == null) {
      // Generate new key
      final key = Hive.generateSecureKey();
      keyString = base64Encode(key);
      await _secureStorage.write(key: _encryptionKeyName, value: keyString);
      return key;
    }
    
    // Return existing key
    return base64Decode(keyString);
  }
  
  // Delete encryption key (on logout)
  static Future<void> deleteEncryptionKey() async {
    await _secureStorage.delete(key: _encryptionKeyName);
  }
}
```

### Encrypt Sensitive Data in Transit

```dart
// lib/core/network/encryption_interceptor.dart
import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class EncryptionInterceptor extends Interceptor {
  final encrypt.Key _key;
  final encrypt.IV _iv;
  late final encrypt.Encrypter _encrypter;
  
  EncryptionInterceptor(String secretKey) 
      : _key = encrypt.Key.fromUtf8(secretKey.padRight(32)),
        _iv = encrypt.IV.fromLength(16) {
    _encrypter = encrypt.Encrypter(encrypt.AES(_key));
  }
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Encrypt sensitive fields
    if (options.data is Map<String, dynamic>) {
      final data = options.data as Map<String, dynamic>;
      
      // Encrypt specific fields
      if (data.containsKey('password')) {
        data['password'] = _encrypt(data['password']);
      }
      if (data.containsKey('sensitive_data')) {
        data['sensitive_data'] = _encrypt(data['sensitive_data']);
      }
      
      options.data = data;
    }
    
    handler.next(options);
  }
  
  String _encrypt(String plainText) {
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }
  
  String _decrypt(String encryptedText) {
    final encrypted = encrypt.Encrypted.fromBase64(encryptedText);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }
}
```

---

## 4. Authentication & Authorization

### Secure Token Storage

```dart
// lib/core/auth/token_manager.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenManager {
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  
  // Store tokens securely
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _secureStorage.write(key: _accessTokenKey, value: accessToken),
      _secureStorage.write(key: _refreshTokenKey, value: refreshToken),
    ]);
  }
  
  // Retrieve access token
  static Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }
  
  // Retrieve refresh token
  static Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }
  
  // Clear tokens (logout)
  static Future<void> clearTokens() async {
    await Future.wait([
      _secureStorage.delete(key: _accessTokenKey),
      _secureStorage.delete(key: _refreshTokenKey),
    ]);
  }
  
  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
```

### Implement Token Refresh

```dart
// lib/core/network/auth_interceptor.dart
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;
  
  AuthInterceptor(this._dio);
  
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add access token to headers
    final token = await TokenManager.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    
    handler.next(options);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final success = await _refreshToken();
      
      if (success) {
        // Retry original request
        try {
          final response = await _dio.fetch(err.requestOptions);
          handler.resolve(response);
          return;
        } catch (e) {
          handler.reject(err);
          return;
        }
      }
      
      // Refresh failed, logout user
      await _handleLogout();
    }
    
    handler.next(err);
  }
  
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await TokenManager.getRefreshToken();
      if (refreshToken == null) return false;
      
      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      
      final newAccessToken = response.data['access_token'];
      final newRefreshToken = response.data['refresh_token'];
      
      await TokenManager.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );
      
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<void> _handleLogout() async {
    await TokenManager.clearTokens();
    // Navigate to login screen
    navigationService.pushNamedAndRemoveUntil('/login');
  }
}
```

### Biometric Authentication

```dart
// lib/core/auth/biometric_auth.dart
import 'package:local_auth/local_auth.dart';

class BiometricAuth {
  static final _auth = LocalAuthentication();
  
  // Check if biometric is available
  static Future<bool> isAvailable() async {
    return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
  }
  
  // Get available biometric types
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    return await _auth.getAvailableBiometrics();
  }
  
  // Authenticate user
  static Future<bool> authenticate({
    required String reason,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}

// Usage in app
class SettingsPage extends StatefulWidget {
  Future<void> _enableBiometric() async {
    final available = await BiometricAuth.isAvailable();
    
    if (!available) {
      showDialog(/* Biometric not available */);
      return;
    }
    
    final authenticated = await BiometricAuth.authenticate(
      reason: 'Enable biometric authentication for Guided',
    );
    
    if (authenticated) {
      await _secureStorage.write(key: 'biometric_enabled', value: 'true');
      showSnackBar('Biometric authentication enabled');
    }
  }
}
```

---

## 5. Input Validation & Sanitization

### Prevent Injection Attacks

```dart
// lib/core/utils/input_validator.dart
class InputValidator {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    // RFC 5322 compliant regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Invalid email address';
    }
    
    return null;
  }
  
  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    
    // Require uppercase, lowercase, number, special char
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain an uppercase letter';
    }
    
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain a lowercase letter';
    }
    
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain a number';
    }
    
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain a special character';
    }
    
    return null;
  }
  
  // Sanitize user input (prevent XSS)
  static String sanitize(String input) {
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('&', '&amp;')
        .trim();
  }
  
  // Validate child age (COPPA compliance)
  static String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return 'Age is required';
    }
    
    final age = int.tryParse(value);
    if (age == null) {
      return 'Invalid age';
    }
    
    if (age < 4 || age > 18) {
      return 'Age must be between 4 and 18';
    }
    
    return null;
  }
}
```

### Firestore Security Rules

```javascript
// firestore.rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return request.auth.uid == userId;
    }
    
    function isParent(userId) {
      let userDoc = get(/databases/$(database)/documents/users/$(userId));
      return isAuthenticated() && 
             userDoc.data.parentId == request.auth.uid;
    }
    
    function isTeacher(classId) {
      let classDoc = get(/databases/$(database)/documents/classes/$(classId));
      return isAuthenticated() &&
             classDoc.data.teacherId == request.auth.uid;
    }
    
    // Users collection
    match /users/{userId} {
      // Users can read their own data
      allow read: if isAuthenticated() && isOwner(userId);
      
      // Users can update their own data (except role)
      allow update: if isAuthenticated() && 
                      isOwner(userId) &&
                      !request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'parentId']);
      
      // Only admins can create users (server-side)
      allow create: if false;
      
      // Users cannot delete themselves
      allow delete: if false;
    }
    
    // Lessons collection
    match /lessons/{lessonId} {
      // Everyone can read lessons
      allow read: if isAuthenticated();
      
      // Only admins/teachers can write
      allow write: if false; // Server-side only
    }
    
    // Progress collection
    match /progress/{userId}/{document=**} {
      // Users can read their own progress
      // Parents can read their children's progress
      allow read: if isAuthenticated() && 
                    (isOwner(userId) || isParent(userId));
      
      // Users can write their own progress
      allow write: if isAuthenticated() && isOwner(userId);
    }
    
    // Classes collection
    match /classes/{classId} {
      // Students and teachers can read class info
      allow read: if isAuthenticated() &&
                    (resource.data.studentIds.hasAny([request.auth.uid]) ||
                     isTeacher(classId));
      
      // Only teachers can modify their classes
      allow write: if isAuthenticated() && isTeacher(classId);
    }
    
    // Deny all other access
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

---

## 6. Secure Camera/ML Processing

### Privacy-Preserving Attention Monitoring

```dart
// lib/features/attention_monitoring/secure_attention_service.dart
class SecureAttentionService {
  // Process video frames locally only
  Stream<AttentionData> monitorAttention() {
    return _cameraController.value.stream.map((image) {
      // Process image locally (never sent to server)
      final faceDetected = _detectFace(image);
      final attentionScore = _calculateAttention(faceDetected);
      
      // Immediately dispose of image
      image.dispose();
      
      // Return only numeric score (no image data)
      return AttentionData(
        score: attentionScore,
        timestamp: DateTime.now(),
      );
    });
  }
  
  // Never store or transmit video frames
  Future<FaceData?> _detectFace(CameraImage image) async {
    final inputImage = _convertToInputImage(image);
    
    try {
      final faces = await _faceDetector.processImage(inputImage);
      
      if (faces.isEmpty) return null;
      
      // Extract only necessary metadata (no images)
      return FaceData(
        headEulerAngleY: faces.first.headEulerAngleY,
        headEulerAngleZ: faces.first.headEulerAngleZ,
        leftEyeOpenProbability: faces.first.leftEyeOpenProbability,
        rightEyeOpenProbability: faces.first.rightEyeOpenProbability,
      );
    } finally {
      // Always dispose input image
      inputImage.dispose();
    }
  }
  
  // Clear indicator when camera is active
  Widget buildCameraIndicator() {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.videocam, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'Camera Active - Local Processing Only',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
```

---

## 7. Secure Logging

### Remove Sensitive Data from Logs

```dart
// lib/core/utils/secure_logger.dart
import 'package:logger/logger.dart';

class SecureLogger {
  static final _logger = Logger(
    filter: ProductionFilter(), // Only log errors in production
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );
  
  // Log with automatic sensitive data redaction
  static void log(
    Level level,
    dynamic message, {
    dynamic error,
    StackTrace? stackTrace,
  }) {
    final sanitizedMessage = _redactSensitiveData(message.toString());
    
    switch (level) {
      case Level.debug:
        _logger.d(sanitizedMessage, error, stackTrace);
        break;
      case Level.info:
        _logger.i(sanitizedMessage, error, stackTrace);
        break;
      case Level.warning:
        _logger.w(sanitizedMessage, error, stackTrace);
        break;
      case Level.error:
        _logger.e(sanitizedMessage, error, stackTrace);
        break;
      default:
        _logger.i(sanitizedMessage, error, stackTrace);
    }
  }
  
  static String _redactSensitiveData(String message) {
    // Redact email addresses
    message = message.replaceAll(
      RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}'),
      '[EMAIL_REDACTED]',
    );
    
    // Redact phone numbers
    message = message.replaceAll(
      RegExp(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b'),
      '[PHONE_REDACTED]',
    );
    
    // Redact credit card numbers
    message = message.replaceAll(
      RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}[\s-]?\d{4}\b'),
      '[CARD_REDACTED]',
    );
    
    // Redact tokens/API keys
    message = message.replaceAll(
      RegExp(r'(token|key|password|secret)["\s:=]+([^\s"&]+)', caseSensitive: false),
      r'$1=[REDACTED]',
    );
    
    return message;
  }
}
```

---

## 8. Security Testing

### Penetration Testing Checklist

- [ ] Test SSL certificate pinning bypass attempts
- [ ] Attempt man-in-the-middle attacks
- [ ] Test API authentication bypass
- [ ] Try SQL injection on inputs
- [ ] Test XSS vulnerabilities
- [ ] Attempt token theft/replay attacks
- [ ] Test for insecure data storage
- [ ] Check for exposed API keys
- [ ] Test biometric authentication bypass
- [ ] Verify proper session management

### Automated Security Scanning

```yaml
# Already configured in .github/workflows/main.yml
security-scan:
  runs-on: ubuntu-latest
  steps:
    - name: Run Trivy scanner
      uses: aquasecurity/trivy-action@master
      with:
        scan-type: 'fs'
        scan-ref: '.'
        format: 'sarif'
        output: 'trivy-results.sarif'
```

---

## Security Checklist

### Development
- [ ] API keys not hardcoded
- [ ] Sensitive data encrypted at rest
- [ ] SSL certificate pinning implemented
- [ ] Input validation on all forms
- [ ] Proper error handling (no sensitive data in errors)
- [ ] Secure logging (no PII in logs)

### Build
- [ ] Code obfuscation enabled
- [ ] Debug info removed from release builds
- [ ] ProGuard rules configured
- [ ] Network security config set
- [ ] App Transport Security configured

### Testing
- [ ] Penetration testing completed
- [ ] Security scan passed
- [ ] Authentication flow tested
- [ ] Authorization rules verified
- [ ] Data encryption tested

### Deployment
- [ ] Secrets properly stored in CI/CD
- [ ] Monitoring alerts configured
- [ ] Incident response plan ready
- [ ] Privacy policy updated
- [ ] Security audit conducted

---

## Security Incident Response

### Detection
- Monitor Firebase Crashlytics for security-related crashes
- Set up alerts for unusual API patterns
- Track failed authentication attempts

### Response Plan
1. **Identify**: Determine nature and scope of incident
2. **Contain**: Isolate affected systems/users
3. **Eradicate**: Remove vulnerability/threat
4. **Recover**: Restore normal operations
5. **Learn**: Post-incident analysis and improvements

### Emergency Contacts
- Security Team Lead: security@guided.app
- Firebase Support: firebase-support@google.com
- Apple Security: product-security@apple.com
- Google Play Security: play-developer-support@google.com

---

## Compliance

### COPPA (Children's Online Privacy Protection Act)
- ✅ Parental consent for users under 13
- ✅ No behavioral advertising for children
- ✅ Minimal data collection
- ✅ Secure data storage
- ✅ Data deletion upon request

### GDPR (General Data Protection Regulation)
- ✅ User consent for data processing
- ✅ Right to access data
- ✅ Right to deletion
- ✅ Data portability
- ✅ Privacy by design

### App Store Requirements
- ✅ Privacy manifest (iOS)
- ✅ Data safety section (Android)
- ✅ Privacy policy link
- ✅ Clear permission requests

---

## Next Steps

After implementing security measures:
1. Conduct security audit
2. Perform penetration testing
3. Update privacy policy
4. Configure monitoring alerts
5. Train team on security practices

Refer to [Monitoring & Analytics Guide](monitoring_analytics_guide.md) next.
