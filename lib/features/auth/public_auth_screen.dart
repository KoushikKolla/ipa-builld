import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'public_auth_service.dart';

class PublicAuthScreen extends StatefulWidget {
  const PublicAuthScreen({super.key});

  @override
  State<PublicAuthScreen> createState() => _PublicAuthScreenState();
}

class _PublicAuthScreenState extends State<PublicAuthScreen> {
  final _auth = PublicAuthService();
  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();

  // Login controllers
  final _loginMobileCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();

  // Signup controllers
  final _fullNameCtrl = TextEditingController();
  final _regMobileCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();
  final _regConfirmCtrl = TextEditingController();

  bool _submitting = false;
  bool _obscureLogin = true;
  bool _obscureSignup = true;
  bool _otpSent = false;
  String? _mobileOtpToken;

  @override
  void dispose() {
    _loginMobileCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _fullNameCtrl.dispose();
    _regMobileCtrl.dispose();
    _regEmailCtrl.dispose();
    _otpCtrl.dispose();
    _regPasswordCtrl.dispose();
    _regConfirmCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? HlpColors.error : HlpColors.primary,
      ),
    );
  }

  Future<void> _submitLogin() async {
    if (!_loginFormKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      final user = await _auth.login(
        mobileNumber: _loginMobileCtrl.text,
        password: _loginPasswordCtrl.text,
      );
      if (!mounted) return;
      _showMsg('Signed in to HolistoPulse!');
      Navigator.of(context).pop(user);
    } catch (err) {
      if (!mounted) return;
      _showMsg(ApiClient.formatError(err), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _sendMobileOtp() async {
    final mob = _regMobileCtrl.text.trim();
    if (mob.length < 10) {
      _showMsg('Enter a valid 10-digit mobile number first.', error: true);
      return;
    }
    try {
      await _auth.sendOtp(target: mob, channel: 'MOBILE');
      if (!mounted) return;
      setState(() => _otpSent = true);
      _showMsg('OTP sent to $mob');
    } catch (err) {
      if (!mounted) return;
      _showMsg(ApiClient.formatError(err), error: true);
    }
  }

  Future<void> _verifyMobileOtp() async {
    final mob = _regMobileCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (otp.isEmpty) {
      _showMsg('Enter the OTP received on your mobile.', error: true);
      return;
    }
    try {
      final token = await _auth.verifyOtp(target: mob, otp: otp, channel: 'MOBILE');
      if (!mounted) return;
      setState(() => _mobileOtpToken = token);
      _showMsg('Mobile OTP verified!');
    } catch (err) {
      if (!mounted) return;
      _showMsg(ApiClient.formatError(err), error: true);
    }
  }

  Future<void> _submitSignup() async {
    if (!_signupFormKey.currentState!.validate() || _submitting) return;
    if (_regPasswordCtrl.text != _regConfirmCtrl.text) {
      _showMsg('Password and Confirm Password do not match.', error: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      final user = await _auth.register(
        fullName: _fullNameCtrl.text,
        mobileNumber: _regMobileCtrl.text,
        email: _regEmailCtrl.text,
        password: _regPasswordCtrl.text,
        confirmPassword: _regConfirmCtrl.text,
        mobileOtpToken: _mobileOtpToken,
      );
      if (!mounted) return;
      _showMsg('Account created! Welcome to HolistoPulse.');
      Navigator.of(context).pop(user);
    } catch (err) {
      if (!mounted) return;
      _showMsg(ApiClient.formatError(err), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('HolistoPulse Account'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Sign In'),
              Tab(text: 'Sign Up'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildLoginTab(),
            _buildSignupTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginTab() {
    return Form(
      key: _loginFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Welcome back',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sign in with your HolistoPulse mobile number to manage consultations and bookings.',
            style: TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _loginMobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile Number *'),
            validator: (v) =>
                (v == null || v.trim().length < 10) ? 'Valid mobile required' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginPasswordCtrl,
            obscureText: _obscureLogin,
            decoration: InputDecoration(
              labelText: 'Password *',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureLogin ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscureLogin = !_obscureLogin),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Password required' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submitting ? null : _submitLogin,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Sign In to HolistoPulse'),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupTab() {
    return Form(
      key: _signupFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Create HolistoPulse Account',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _fullNameCtrl,
            decoration: const InputDecoration(labelText: 'Full Name *'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _regMobileCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mobile Number *'),
                  validator: (v) =>
                      (v == null || v.trim().length < 10) ? '10 digits' : null,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: _sendMobileOtp,
                  child: const Text('Send OTP'),
                ),
              ),
            ],
          ),
          if (_otpSent) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Mobile OTP'),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: _verifyMobileOtp,
                    child: Text(_mobileOtpToken != null ? 'Verified' : 'Verify'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _regEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPasswordCtrl,
            obscureText: _obscureSignup,
            decoration: InputDecoration(
              labelText: 'Password *',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureSignup ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscureSignup = !_obscureSignup),
              ),
            ),
            validator: (v) =>
                (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regConfirmCtrl,
            obscureText: _obscureSignup,
            decoration: const InputDecoration(labelText: 'Confirm Password *'),
            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submitting ? null : _submitSignup,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Create Account'),
          ),
        ],
      ),
    );
  }
}
