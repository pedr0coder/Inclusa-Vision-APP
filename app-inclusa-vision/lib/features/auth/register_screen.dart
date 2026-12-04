import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  bool _obscure = true;
  String _disability = 'Visão Subnormal';

  static const _disabilities = [
    'Visão Subnormal', 'Cegueira Total', 'Baixa Visão',
    'Deficiência Visual Parcial', 'Daltonismo', 'Prefiro não informar',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    _phoneCtrl.dispose(); _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(),
      password: _passCtrl.text, phone: _phoneCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text) ?? 0, disability: _disability,
    );
    if (mounted) {
      if (ok) {
        Navigator.pushReplacementNamed(context, '/');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(auth.errorMessage ?? 'Erro ao cadastrar.'),
          backgroundColor: kError,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loading = context.watch<AuthProvider>().status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: isDark ? kBackgroundDark : kBackground,
      appBar: AppBar(
        title: const Text('Criar Conta'),
        leading: Semantics(
          label: 'Voltar para o login', button: true,
          child: const BackButton(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bem-vindo ao Inclusa Vision!',
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700,
                        color: isDark ? kTextPrimaryDark : kTextPrimary)),
                const SizedBox(height: 6),
                Text('Preencha seus dados para começar.',
                    style: GoogleFonts.inter(fontSize: 15, color: isDark ? kTextSecondaryDark : kTextSecondary)),
                const SizedBox(height: 28),

                // Nome
                Semantics(label: 'Campo Nome Completo', textField: true,
                  child: TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Nome Completo', prefixIcon: Icon(Icons.person_outline_rounded)),
                    validator: (v) => v == null || v.isEmpty ? 'Informe seu nome.' : null,
                  ),
                ),
                const SizedBox(height: 14),

                // E-mail
                Semantics(label: 'Campo E-mail', textField: true,
                  child: TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.email_outlined)),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Informe seu e-mail.';
                      if (!v.contains('@')) return 'E-mail inválido.';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Senha
                Semantics(label: 'Campo Senha', textField: true,
                  child: TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Senha', prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: Semantics(
                        label: _obscure ? 'Mostrar senha' : 'Ocultar senha', button: true,
                        child: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Informe uma senha.';
                      if (v.length < 6) return 'Mínimo 6 caracteres.';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Telefone + Idade
                Row(children: [
                  Expanded(flex: 3,
                    child: Semantics(label: 'Campo Telefone', textField: true,
                      child: TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Telefone', prefixIcon: Icon(Icons.phone_outlined)),
                        validator: (v) => v == null || v.isEmpty ? 'Informe seu telefone.' : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(flex: 2,
                    child: Semantics(label: 'Campo Idade', textField: true,
                      child: TextFormField(
                        controller: _ageCtrl,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(labelText: 'Idade', prefixIcon: Icon(Icons.cake_outlined)),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Informe a idade.';
                          final a = int.tryParse(v);
                          if (a == null || a < 1 || a > 120) return 'Inválida.';
                          return null;
                        },
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 14),

                // Deficiência
                Semantics(
                  label: 'Selecionar tipo de deficiência. Selecionado: $_disability',
                  child: DropdownButtonFormField<String>(
                    value: _disability,
                    decoration: const InputDecoration(labelText: 'Tipo de Deficiência', prefixIcon: Icon(Icons.accessibility_new_rounded)),
                    items: _disabilities.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) { if (v != null) setState(() => _disability = v); },
                  ),
                ),
                const SizedBox(height: 36),

                // Cadastrar
                Semantics(label: 'Criar minha conta no Inclusa Vision', button: true,
                  child: SizedBox(
                    width: double.infinity, height: 56,
                    child: ElevatedButton(
                      onPressed: loading ? null : _register,
                      child: loading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : const Text('Cadastrar'),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
