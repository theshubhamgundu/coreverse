import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saveup_flutter/providers/security_provider.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Settings'),
      ),
      body: Consumer<SecurityProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Security Overview Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue[700]!, Colors.blue[500]!],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.security, color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Security',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getSecurityLevel(provider),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Biometric Authentication
              _buildSecurityOption(
                context,
                'Biometric Authentication',
                'Use fingerprint or face ID to unlock',
                Icons.fingerprint,
                provider.biometricEnabled,
                (value) => _toggleBiometric(context, provider, value),
              ),

              // PIN Lock
              _buildSecurityOption(
                context,
                'PIN Lock',
                'Set a 4-digit PIN to secure your app',
                Icons.pin,
                provider.pinEnabled,
                (value) => _togglePin(context, provider, value),
              ),

              // Two-Factor Authentication
              _buildSecurityOption(
                context,
                'Two-Factor Authentication',
                'Add an extra layer of security',
                Icons.verified_user,
                provider.twoFactorEnabled,
                (value) => _toggleTwoFactor(context, provider, value),
              ),

              const SizedBox(height: 24),

              // Security Tips
              const Text(
                'Security Tips',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildTipCard(
                'Enable Multiple Layers',
                'Use both biometric and PIN for maximum security',
                Icons.layers,
                Colors.blue,
              ),
              _buildTipCard(
                'Regular Updates',
                'Keep your app updated for latest security patches',
                Icons.system_update,
                Colors.green,
              ),
              _buildTipCard(
                'Strong PIN',
                'Avoid using obvious PINs like 1234 or your birthday',
                Icons.lock,
                Colors.orange,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSecurityOption(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue[700]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getSecurityLevel(SecurityProvider provider) {
    int level = 0;
    if (provider.biometricEnabled) level++;
    if (provider.pinEnabled) level++;
    if (provider.twoFactorEnabled) level++;

    if (level == 3) return 'Maximum Security';
    if (level == 2) return 'High Security';
    if (level == 1) return 'Medium Security';
    return 'Basic Security';
  }

  void _toggleBiometric(BuildContext context, SecurityProvider provider, bool value) {
    if (value) {
      // In a real app, check if biometric is available
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Enable Biometric'),
          content: const Text(
            'Biometric authentication will be required to access the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.toggleBiometric(true);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Biometric authentication enabled')),
                );
              },
              child: const Text('Enable'),
            ),
          ],
        ),
      );
    } else {
      provider.toggleBiometric(false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biometric authentication disabled')),
      );
    }
  }

  void _togglePin(BuildContext context, SecurityProvider provider, bool value) {
    if (value) {
      _showSetPinDialog(context, provider);
    } else {
      provider.setPin('');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN lock disabled')),
      );
    }
  }

  void _showSetPinDialog(BuildContext context, SecurityProvider provider) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              decoration: const InputDecoration(
                labelText: 'Enter 4-digit PIN',
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (pinController.text.length == 4 &&
                  pinController.text == confirmController.text) {
                provider.setPin(pinController.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN set successfully')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PINs do not match or invalid')),
                );
              }
            },
            child: const Text('Set PIN'),
          ),
        ],
      ),
    );
  }

  void _toggleTwoFactor(BuildContext context, SecurityProvider provider, bool value) {
    if (value) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Enable 2FA'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Two-factor authentication adds an extra layer of security.'),
              const SizedBox(height: 16),
              const Text(
                'Setup Instructions:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('1. Download an authenticator app'),
              const Text('2. Scan the QR code (demo mode)'),
              const Text('3. Enter the 6-digit code'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'QR Code Placeholder',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.toggleTwoFactor(true);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('2FA enabled')),
                );
              },
              child: const Text('Enable'),
            ),
          ],
        ),
      );
    } else {
      provider.toggleTwoFactor(false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('2FA disabled')),
      );
    }
  }
}
