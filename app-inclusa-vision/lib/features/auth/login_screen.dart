import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(e.toString()),
      backgroundColor: kError,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    try {
      final ok = await auth.signIn(_emailCtrl.text.trim(), _passCtrl.text);
      if (mounted) {
        if (ok) {
          Navigator.pushReplacementNamed(context, '/');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(auth.errorMessage ?? 'Erro ao fazer login.'),
            backgroundColor: kError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        }
      }
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _anonymous() async {
    try {
      await context.read<AuthProvider>().signInAnonymously();
      if (mounted) Navigator.pushReplacementNamed(context, '/');
    } catch (e) {
      _showError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loading = context.watch<AuthProvider>().status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: isDark ? kBackgroundDark : kBackground,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // ── Logo ──────────────────────────────────────────────
                    Semantics(
                      label: 'Inclusa Vision. Transporte acessível para todos.',
                      child: Column(children: [
                        Container(
                          width: 88, height: 88,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [kPrimary, kPrimaryLight],
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 8))],
                          ),
                          child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 48),
                        ),
                        const SizedBox(height: 16),
                        Text('Inclusa Vision', style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w800, color: kPrimary, letterSpacing: -1)),
                        const SizedBox(height: 6),
                        Text('Transporte acessível para todos', style: GoogleFonts.inter(fontSize: 15, color: kTextSecondary)),
                      ]),
                    ),

                    const SizedBox(height: 48),

                    // ── E-mail ─────────────────────────────────────────────
                    Semantics(
                      label: 'Campo de e-mail', textField: true,
                      child: TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'E-mail', hintText: 'seu@email.com', prefixIcon: Icon(Icons.email_outlined)),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Informe seu e-mail.';
                          if (!v.contains('@')) return 'E-mail inválido.';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Senha ──────────────────────────────────────────────
                    Semantics(
                      label: 'Campo de senha', textField: true,
                      child: TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _signIn(),
                        decoration: InputDecoration(
                          labelText: 'Senha', hintText: 'Mínimo 6 caracteres',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: Semantics(
                            label: _obscure ? 'Mostrar senha' : 'Ocultar senha', button: true,
                            child: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Informe sua senha.';
                          if (v.length < 6) return 'Senha mínima: 6 caracteres.';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Entrar ─────────────────────────────────────────────
                    Semantics(
                      label: 'Entrar com e-mail e senha', button: true,
                      child: SizedBox(
                        width: double.infinity, height: 56,
                        child: ElevatedButton(
                          onPressed: loading ? null : _signIn,
                          child: loading
                              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : const Text('Entrar'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ── Anônimo ────────────────────────────────────────────
                    Semantics(
                      label: 'Entrar sem criar conta, como usuário anônimo', button: true,
                      child: SizedBox(
                        width: double.infinity, height: 56,
                        child: OutlinedButton(
                          onPressed: loading ? null : _anonymous,
                          child: const Text('Entrar sem conta'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Cadastro ───────────────────────────────────────────
                    Semantics(
                      label: 'Não tem conta? Toque para se cadastrar.', button: true,
                      child: TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/register'),
                        style: TextButton.styleFrom(minimumSize: const Size(200, 48)),
                        child: RichText(text: TextSpan(
                          style: GoogleFonts.inter(fontSize: 14, color: kTextSecondary),
                          children: [
                            const TextSpan(text: 'Não tem conta? '),
                            TextSpan(text: 'Cadastre-se', style: GoogleFonts.inter(color: kPrimary, fontWeight: FontWeight.w600)),
                          ],
                        )),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
