import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/accessibility_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/voice_service.dart';
import '../../core/widgets/voice_fab.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final VoiceService _voice = VoiceService();
  bool _editing = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _ageCtrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _ageCtrl = TextEditingController(text: user?.age.toString() ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    await auth.updateProfile(user.copyWith(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text) ?? user.age,
    ));
    if (mounted) {
      setState(() => _editing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Semantics(
            label: 'Perfil atualizado com sucesso.',
            child: const Text('Perfil atualizado com sucesso!'),
          ),
          backgroundColor: kSuccess,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sair da conta?', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text('Você será desconectado do Inclusa Vision.',
            style: GoogleFonts.inter(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kError),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuthProvider>().signOut();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? kBackgroundDark : kBackground;
    final cardBg = isDark ? kCardDark : kSurface;
    final border = isDark ? kBorderDark : kBorderLight;
    final textColor = isDark ? kTextPrimaryDark : kTextPrimary;
    final subColor = isDark ? kTextSecondaryDark : kTextSecondary;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text('Perfil', style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: textColor)),
        leading: Semantics(label: 'Voltar ao início', button: true, child: const BackButton()),
        actions: [
          Semantics(
            label: _editing ? 'Cancelar edição do perfil' : 'Editar perfil', button: true,
            child: TextButton(
              onPressed: () => setState(() {
                if (_editing) {
                  // Restaurar valores
                  _nameCtrl.text = user.name;
                  _phoneCtrl.text = user.phone;
                  _ageCtrl.text = user.age.toString();
                }
                _editing = !_editing;
              }),
              child: Text(_editing ? 'Cancelar' : 'Editar',
                  style: GoogleFonts.inter(color: kPrimary, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(
              children: [
                // ── Avatar ─────────────────────────────────────────────
                Semantics(
                  label: 'Avatar do usuário ${user.name}',
                  child: Column(children: [
                    Stack(
                      children: [
                        Container(
                          width: 100, height: 100,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [kPrimary, kPrimaryLight],
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 6))],
                          ),
                          child: Center(
                            child: Text(
                              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                              style: GoogleFonts.inter(fontSize: 44, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                          ),
                        ),
                        if (!user.isAnonymous)
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              width: 30, height: 30,
                              decoration: BoxDecoration(
                                color: kSuccess, shape: BoxShape.circle,
                                border: Border.all(color: isDark ? kBackgroundDark : Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(user.name,
                        style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: textColor)),
                    const SizedBox(height: 4),
                    Text(user.disability,
                        style: GoogleFonts.inter(fontSize: 13, color: subColor)),
                  ]),
                ),

                const SizedBox(height: 28),

                // ── Dados ───────────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: cardBg, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      if (_editing) ...[
                        _EditField(
                          label: 'Nome', ctrl: _nameCtrl,
                          icon: Icons.person_outline_rounded, textColor: textColor,
                        ),
                        Divider(color: border, height: 1),
                        _EditField(
                          label: 'Telefone', ctrl: _phoneCtrl,
                          icon: Icons.phone_outlined, textColor: textColor,
                          keyboardType: TextInputType.phone,
                        ),
                        Divider(color: border, height: 1),
                        _EditField(
                          label: 'Idade', ctrl: _ageCtrl,
                          icon: Icons.cake_outlined, textColor: textColor,
                          keyboardType: TextInputType.number,
                        ),
                      ] else ...[
                        _InfoTile(icon: Icons.person_outline_rounded, label: 'Nome', value: user.name,
                            textColor: textColor, subColor: subColor, border: border),
                        Divider(color: border, height: 1),
                        _InfoTile(icon: Icons.email_outlined, label: 'E-mail',
                            value: user.isAnonymous ? 'Acesso anônimo' : user.email,
                            textColor: textColor, subColor: subColor, border: border),
                        Divider(color: border, height: 1),
                        _InfoTile(icon: Icons.phone_outlined, label: 'Telefone',
                            value: user.phone.isEmpty ? 'Não informado' : user.phone,
                            textColor: textColor, subColor: subColor, border: border),
                        Divider(color: border, height: 1),
                        _InfoTile(icon: Icons.cake_outlined, label: 'Idade',
                            value: user.age > 0 ? '${user.age} anos' : 'Não informado',
                            textColor: textColor, subColor: subColor, border: border),
                        Divider(color: border, height: 1),
                        _InfoTile(icon: Icons.accessibility_new_rounded, label: 'Deficiência',
                            value: user.disability,
                            textColor: textColor, subColor: subColor, border: border),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Botão Salvar (modo edição) ──────────────────────────
                if (_editing)
                  Semantics(
                    label: 'Salvar alterações do perfil', button: true,
                    child: SizedBox(
                      width: double.infinity, height: 56,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        child: const Text('Salvar Alterações'),
                      ),
                    ),
                  ),

                if (!_editing) ...[
                  // ── Sair da conta ─────────────────────────────────────
                  Semantics(
                    label: 'Sair da conta do Inclusa Vision', button: true,
                    child: SizedBox(
                      width: double.infinity, height: 56,
                      child: OutlinedButton(
                        onPressed: _signOut,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kError,
                          side: const BorderSide(color: kError, width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.logout_rounded, size: 20),
                          const SizedBox(width: 8),
                          const Text('Sair da conta'),
                        ]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // FAB Voz
          Positioned(
            bottom: 24, left: 0, right: 0,
            child: Center(child: VoiceFAB(voiceService: _voice)),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color textColor, subColor, border;
  const _InfoTile({required this.icon, required this.label, required this.value,
      required this.textColor, required this.subColor, required this.border});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: kPrimary, size: 20),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: GoogleFonts.inter(fontSize: 11, color: subColor, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(value, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: textColor)),
          ]),
        ]),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData icon;
  final Color textColor;
  final TextInputType? keyboardType;
  const _EditField({required this.label, required this.ctrl, required this.icon,
      required this.textColor, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Semantics(
        label: 'Campo $label editável', textField: true,
        child: TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: kPrimary),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
          ),
        ),
      ),
    );
  }
}
