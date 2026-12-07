import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_state.dart';
import '../theme/app_theme.dart';

import 'terms_conditions_page.dart';
import 'privacy_policy_page.dart';

enum _AuthScreen { login, register, profile }

class AuthenticationPage extends StatelessWidget {
  final AuthState? authState;
  final bool initialRegister;

  const AuthenticationPage({
    super.key,
    this.authState,
    this.initialRegister = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthState>.value(
      value: authState ?? AuthState.instance,
      child: _AuthenticationView(
        initialRegister: initialRegister,
      ),
    );
  }
}

class _AuthenticationView extends StatefulWidget {
  final bool initialRegister;

  const _AuthenticationView({
    required this.initialRegister,
  });

  @override
  State<_AuthenticationView> createState() =>
      _AuthenticationViewState();
}

class _AuthenticationViewState extends State<_AuthenticationView> {
  late _AuthScreen _screen;
  bool _checkingSession = true;
  bool _sessionCheckStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_sessionCheckStarted) {
      _sessionCheckStarted = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _restoreSession();
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _screen = widget.initialRegister
        ? _AuthScreen.register
        : _AuthScreen.login;
  }

  Future<void> _restoreSession() async {
    final auth = context.read<AuthState>();

    try {
      if (auth.isLoggedIn) {
        await auth.getProfile();
      }

      if (!mounted) return;

      setState(() {
       _screen = auth.isLoggedIn
      ? _AuthScreen.profile
      : widget.initialRegister
          ? _AuthScreen.register
          : _AuthScreen.login;
        _checkingSession = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _screen = _AuthScreen.login;
        _checkingSession = false;
      });
    }
  }

  void _showLogin() {
    setState(() {
      _screen = _AuthScreen.login;
    });
  }

  void _showRegister() {
    setState(() {
      _screen = _AuthScreen.register;
    });
  }

  void _showProfile() {
    setState(() {
      _screen = _AuthScreen.profile;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingSession) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    switch (_screen) {
      case _AuthScreen.login:
        return _LoginTab(
          onLoggedIn: _showProfile,
          onOpenRegister: _showRegister,
        );

      case _AuthScreen.register:
        return _RegisterTab(onRegistered: _showLogin, onOpenLogin: _showLogin);

      case _AuthScreen.profile:
        return _ProfileTab(onLoggedOut: _showLogin, onOpenLogin: _showLogin);
    }
  }
}

InputDecoration _authInput(
  String label, {
  String? hint,
  IconData? icon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: const Color(0xFFF1F4F8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFD9E4DF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.green, width: 2),
    ),
  );
}

class _AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _AuthHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 31,
            backgroundColor: AppColors.yellow,
            child: Icon(
              Icons.restaurant_menu,
              size: 32,
              color: AppColors.green,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  final Widget child;

  const _AuthCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Card(
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    );
  }
}

class _AuthError extends StatelessWidget {
  final String message;

  const _AuthError(this.message);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _LoginTab extends StatefulWidget {
  final VoidCallback onLoggedIn;
  final VoidCallback onOpenRegister;

  const _LoginTab({required this.onLoggedIn, required this.onOpenRegister});

  @override
  State<_LoginTab> createState() => _LoginTabState();
}

class _LoginTabState extends State<_LoginTab> {
  final _formKey = GlobalKey<FormState>();

  final _username = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    if (_loading) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthState>().login(
        username: _username.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      _password.clear();

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Login berhasil!')));

      widget.onLoggedIn();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _AuthHeader(
          title: 'Welcome To OlahRasa',
          subtitle: 'Track what you eat, feel what you gain.',
        ),
        const SizedBox(height: 16),
        _AuthCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LOG IN',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _username,
                  textInputAction: TextInputAction.next,
                  decoration: _authInput(
                    'USERNAME',
                    hint: 'Masukkan username',
                    icon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: !_showPassword,
                  decoration: _authInput(
                    'PASSWORD',
                    hint: 'Masukkan password',
                    icon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      tooltip: _showPassword
                          ? 'Sembunyikan password'
                          : 'Lihat password',
                      icon: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading ? null : _submitLogin,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('LOG IN'),
                  ),
                ),
                if (_error != null) _AuthError(_error!),
                const SizedBox(height: 16),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text("Don't have an account? "),
                      TextButton(
                        onPressed: widget.onOpenRegister,
                        child: const Text('SIGN UP'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RegisterTab extends StatefulWidget {
  final VoidCallback onRegistered;
  final VoidCallback onOpenLogin;

  const _RegisterTab({required this.onRegistered, required this.onOpenLogin});

  @override
  State<_RegisterTab> createState() => _RegisterTabState();
}

class _RegisterTabState extends State<_RegisterTab> {
  final _formKey = GlobalKey<FormState>();

  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _loading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _agreedToPrivacy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    if (_loading || !_agreedToPrivacy) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthState>().register(
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        confirmPassword: _confirmPassword.text,
        privacyConsent: _agreedToPrivacy,
      );

      if (!mounted) return;

      _password.clear();
      _confirmPassword.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil. Silakan login.')),
      );

      widget.onRegistered();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _AuthHeader(
          title: 'Buat Akun OlahRasa',
          subtitle: 'Start your diet journey with OlahRasa.',
        ),
        const SizedBox(height: 16),
        _AuthCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SIGN UP',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _username,
                  textInputAction: TextInputAction.next,
                  decoration: _authInput(
                    'NAME',
                    hint: 'Masukkan username',
                    icon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _authInput(
                    'EMAIL',
                    hint: 'Masukkan email',
                    icon: Icons.email_outlined,
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';

                    if (email.isEmpty) {
                      return 'Email wajib diisi';
                    }

                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return 'Format email tidak valid';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: !_showPassword,
                  decoration: _authInput(
                    'PASSWORD',
                    hint: 'Masukkan password',
                    icon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      tooltip: _showPassword
                          ? 'Sembunyikan password'
                          : 'Lihat password',
                      icon: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password wajib diisi';
                    }

                    if (value.length < 8) {
                      return 'Password minimal 8 karakter';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPassword,
                  obscureText: !_showConfirmPassword,
                  decoration: _authInput(
                    'RE-TYPE PASSWORD',
                    hint: 'Konfirmasi password',
                    icon: Icons.lock_reset,
                    suffixIcon: IconButton(
                      tooltip: _showConfirmPassword
                          ? 'Sembunyikan konfirmasi password'
                          : 'Lihat konfirmasi password',
                      icon: Icon(
                        _showConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _showConfirmPassword = !_showConfirmPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Konfirmasi password wajib diisi';
                    }

                    if (value != _password.text) {
                      return 'Password tidak cocok';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 12),
                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _agreedToPrivacy,
                      activeColor: AppColors.onboardingGreen,
                      onChanged: _loading
                          ? null
                          : (value) {
                              setState(() {
                                _agreedToPrivacy = value ?? false;
                              });
                            },
                    ),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('I agree to the '),

                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const TermsConditionsPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Terms & Conditions',
                                style: TextStyle(
                                  color: AppColors.onboardingGreen,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),

                            const Text(' and '),

                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const PrivacyPolicyPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Privacy Policy.',
                                style: TextStyle(
                                  color: AppColors.onboardingGreen,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading || !_agreedToPrivacy
                        ? null
                        : _submitRegister,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('SIGN UP'),
                  ),
                ),
                if (_error != null) _AuthError(_error!),
                const SizedBox(height: 16),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Already have an account? '),
                      TextButton(
                        onPressed: widget.onOpenLogin,
                        child: const Text('LOG IN'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final VoidCallback onLoggedOut;
  final VoidCallback onOpenLogin;

  const _ProfileTab({required this.onLoggedOut, required this.onOpenLogin});

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  late Future<Map<String, dynamic>> _profileFuture;

  bool _loggingOut = false;
  String? _logoutError;

  @override
  void initState() {
    super.initState();

    _profileFuture = context.read<AuthState>().getProfile();
  }

  void _refreshProfile() {
    setState(() {
      _profileFuture = context.read<AuthState>().getProfile();
    });
  }

  Future<void> _submitLogout() async {
    if (_loggingOut) return;

    final auth = context.read<AuthState>();

    setState(() {
      _loggingOut = true;
      _logoutError = null;
    });

    try {
      await auth.logout();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Logout berhasil')));

      widget.onLoggedOut();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sesi lokal diakhiri, tetapi logout server '
            'belum dapat dipastikan.',
          ),
        ),
      );

      if (!auth.isLoggedIn) {
        widget.onLoggedOut();
      } else {
        setState(() {
          _logoutError = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.green),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 54,
                    color: AppColors.green,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum bisa menampilkan profil.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Silakan login terlebih dahulu '
                    'atau periksa koneksi ke server.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _refreshProfile,
                    child: const Text('Coba Lagi'),
                  ),
                  TextButton(
                    onPressed: widget.onOpenLogin,
                    child: const Text('Ke Login'),
                  ),
                ],
              ),
            ),
          );
        }

        final profile = snapshot.data!;

        final username = (profile['username'] ?? '').toString();

        final email = (profile['email'] ?? '').toString();

        final initial = username.isEmpty ? '?' : username[0].toUpperCase();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.yellow,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My Profile',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Welcome back, $username!',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _AuthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Account Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Username'),
                    subtitle: Text(username),
                  ),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email'),
                    subtitle: Text(email.isEmpty ? 'Belum diisi' : email),
                  ),
                  ListTile(
                    leading: const Icon(Icons.verified_outlined),
                    title: const Text('Email Status'),
                    subtitle: Text(
                      profile['email_verified'] == true
                          ? 'Verified'
                          : 'Belum diverifikasi',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.link),
                    title: const Text('Google Account'),
                    subtitle: Text(
                      profile['google_connected'] == true
                          ? 'Connected'
                          : 'Not Connected',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _AuthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Account Settings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Keluar dari akun OlahRasa '
                    'pada perangkat ini.',
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _loggingOut ? null : _submitLogout,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: const Icon(Icons.logout),
                      label: Text(_loggingOut ? 'Memproses...' : 'Logout'),
                    ),
                  ),
                  if (_logoutError != null) _AuthError(_logoutError!),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
