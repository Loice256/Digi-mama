import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/digimama_theme.dart';
import '../../core/theme/digimama_typography.dart';
import '../../shared/models/maternal_models.dart';
import '../../shared/providers/app_providers.dart';

/// Custom dark SOS emergency screen with glowing emergency trigger,
/// loved-one emergency contact inputs, and one-tap calling.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen>
    with SingleTickerProviderStateMixin {
  static const _callChannel =
      MethodChannel('org.digimama.digimama_app/emergency_call');

  static const _relationships = <String>[
    'Partner',
    'Mother',
    'Sister',
    'Midwife',
    'Friend',
  ];

  late final AnimationController _pulseCtrl;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedRelationship = 'Partner';
  String? _editingContactId;
  bool _showContactForm = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _sanitizePhone(String raw) {
    final trimmed = raw.trim();
    final buffer = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      if ((ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) ||
          (ch == '+' && buffer.isEmpty)) {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  Future<void> _callContact(EmergencyContact contact) async {
    final dialable = _sanitizePhone(contact.phone);
    if (dialable.isEmpty) return;

    var launched = false;
    try {
      launched = await _callChannel.invokeMethod<bool>(
            'dialNumber',
            {'phone': dialable},
          ) ??
          false;
    } catch (_) {
      launched = false;
    }

    if (!launched) {
      await Clipboard.setData(ClipboardData(text: contact.phone));
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1F2429),
        content: Text(
          launched
              ? 'Opening dialer for ${contact.name} (${contact.phone})'
              : 'Ready to call ${contact.name}: ${contact.phone} (copied)',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _saveEmergencyContact() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final digits = _sanitizePhone(phone).replaceAll('+', '');

    if (name.isEmpty) {
      setState(() => _formError = 'Please enter your loved one\'s name.');
      return;
    }
    if (digits.length < 7) {
      setState(() => _formError = 'Please enter a valid phone number.');
      return;
    }

    await ref.read(emergencyContactsProvider.notifier).saveContact(
          existingId: _editingContactId,
          name: name,
          relationship: _selectedRelationship,
          phone: phone,
        );

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _formError = null;
      _editingContactId = null;
      _showContactForm = false;
      _nameController.clear();
      _phoneController.clear();
      _selectedRelationship = 'Partner';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF1F2429),
        content: Text(
          'Emergency contact saved. Tap it anytime to call.',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  void _startEditing(EmergencyContact contact) {
    setState(() {
      _editingContactId = contact.id;
      _nameController.text = contact.name;
      _phoneController.text = contact.phone;
      _selectedRelationship = _relationships.contains(contact.relationship)
          ? contact.relationship
          : 'Partner';
      _formError = null;
      _showContactForm = true;
    });
  }

  void _handleEmergencyTap(List<EmergencyContact> contacts) {
    if (contacts.isNotEmpty) {
      _callContact(contacts.first);
      return;
    }
    setState(() {
      _showContactForm = true;
      _formError = 'Save a loved one\'s number below for one-tap SOS calling.';
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(emergencyContactsProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final showForm = _showContactForm || contacts.isEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF060709),
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    button: true,
                    label: 'Back',
                    child: InkWell(
                      onTap: widget.onBack,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                  if (contacts.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _showContactForm = !_showContactForm;
                          _editingContactId = null;
                          _formError = null;
                          if (_showContactForm) {
                            _nameController.clear();
                            _phoneController.clear();
                          }
                        });
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      icon: Icon(
                        _showContactForm
                            ? Icons.close_rounded
                            : Icons.person_add_alt_1_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _showContactForm ? 'Cancel' : 'Add Contact',
                        style: DigiMamaTypography.caption(color: Colors.white)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero SOS Heading
                    Text(
                      'SOS',
                      textAlign: TextAlign.center,
                      style: DigiMamaTypography.heroTitle(color: Colors.white)
                          .copyWith(
                        fontSize: 54,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'EXPERT HELP. ANYTIME.',
                      textAlign: TextAlign.center,
                      style: DigiMamaTypography.overline(
                        color: Colors.white.withValues(alpha: 0.86),
                      ).copyWith(
                        fontSize: 12.5,
                        letterSpacing: 3.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Concentric Glowing Red Emergency Button
                    Center(
                      child: AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (context, child) {
                          final pulse =
                              reduceMotion ? 0.5 : _pulseCtrl.value;
                          final outerScale = 1.0 + (pulse * 0.045);
                          return Transform.scale(
                            scale: outerScale,
                            child: child,
                          );
                        },
                        child: Semantics(
                          button: true,
                          label: contacts.isNotEmpty
                              ? 'Tap for emergency call to ${contacts.first.name}'
                              : 'Tap for emergency',
                          child: GestureDetector(
                            onTap: () => _handleEmergencyTap(contacts),
                            child: Container(
                              width: 248,
                              height: 248,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    const Color(0xFFDC2626)
                                        .withValues(alpha: 0.34),
                                    const Color(0xFF991B1B)
                                        .withValues(alpha: 0.14),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.45, 0.78, 1.0],
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 204,
                                height: 204,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFEF4444)
                                        .withValues(alpha: 0.25),
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 156,
                                  height: 156,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const RadialGradient(
                                      colors: [
                                        Color(0xFFEF2323),
                                        Color(0xFFCC1414),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFEF4444)
                                            .withValues(alpha: 0.52),
                                        blurRadius: 34,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'TAP FOR',
                                        style: DigiMamaTypography.overline(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                        ).copyWith(
                                          fontSize: 11,
                                          letterSpacing: 1.4,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'EMERGENCY',
                                        textAlign: TextAlign.center,
                                        style: DigiMamaTypography.cardTitle(
                                          color: Colors.white,
                                        ).copyWith(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                      if (contacts.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          contacts.first.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DigiMamaTypography.caption(
                                            color: Colors.white
                                                .withValues(alpha: 0.92),
                                          ).copyWith(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Saved Loved-One Contacts (Tap to Call)
                    if (contacts.isNotEmpty) ...[
                      Text(
                        'SAVED EMERGENCY CONTACTS · TAP TO CALL',
                        style: DigiMamaTypography.overline(
                          color: Colors.white.withValues(alpha: 0.72),
                        ).copyWith(letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 10),
                      ...contacts.map(
                        (contact) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Semantics(
                            button: true,
                            label: 'Call ${contact.name} at ${contact.phone}',
                            child: InkWell(
                              onTap: () => _callContact(contact),
                              borderRadius: BorderRadius.circular(
                                DigiMamaRadii.milestoneCard,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF14161A),
                                  borderRadius: BorderRadius.circular(
                                    DigiMamaRadii.milestoneCard,
                                  ),
                                  border: Border.all(
                                    color: const Color(0xFFEF4444)
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFDC2626),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.call_rounded,
                                        color: Colors.white,
                                        size: 21,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  contact.name,
                                                  style: DigiMamaTypography
                                                      .bodyMedium(
                                                    color: Colors.white,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                ),
                                                child: Text(
                                                  contact.relationship,
                                                  style: DigiMamaTypography
                                                      .caption(
                                                    color: Colors.white70,
                                                  ).copyWith(fontSize: 10.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            contact.phone,
                                            style: DigiMamaTypography.caption(
                                              color: const Color(0xFFFCA5A5),
                                            ).copyWith(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _startEditing(contact),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: Colors.white60,
                                        size: 19,
                                      ),
                                      tooltip: 'Edit contact',
                                    ),
                                    IconButton(
                                      onPressed: () => ref
                                          .read(
                                            emergencyContactsProvider.notifier,
                                          )
                                          .deleteContact(contact.id),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.white54,
                                        size: 19,
                                      ),
                                      tooltip: 'Remove contact',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],

                    // Inputs to Save Loved One's Emergency Contact
                    if (showForm) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131519),
                          borderRadius:
                              BorderRadius.circular(DigiMamaRadii.bentoCard),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _editingContactId == null
                                  ? 'SAVE LOVED ONE CONTACT'
                                  : 'EDIT EMERGENCY CONTACT',
                              style: DigiMamaTypography.overline(
                                color: const Color(0xFFF87171),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add a close loved one so you can tap and call them right away.',
                              style: DigiMamaTypography.caption(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Loved one\'s name (e.g. Grace)',
                                hintStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                                fillColor: const Color(0xFF1D2026),
                                prefixIcon: const Icon(
                                  Icons.person_outline_rounded,
                                  color: Colors.white70,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    DigiMamaRadii.input,
                                  ),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.16),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    DigiMamaRadii.input,
                                  ),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFEF4444),
                                    width: 1.8,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _relationships.map((rel) {
                                final selected = _selectedRelationship == rel;
                                return ChoiceChip(
                                  label: Text(rel),
                                  selected: selected,
                                  onSelected: (_) => setState(
                                    () => _selectedRelationship = rel,
                                  ),
                                  selectedColor: const Color(0xFFDC2626),
                                  backgroundColor: const Color(0xFF1D2026),
                                  labelStyle: DigiMamaTypography.caption(
                                    color: selected
                                        ? Colors.white
                                        : Colors.white70,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                  shape: const StadiumBorder(),
                                  side: BorderSide.none,
                                  showCheckmark: false,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Phone number (e.g. +256 700 123 456)',
                                hintStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                                fillColor: const Color(0xFF1D2026),
                                prefixIcon: const Icon(
                                  Icons.phone_outlined,
                                  color: Colors.white70,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    DigiMamaRadii.input,
                                  ),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.16),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    DigiMamaRadii.input,
                                  ),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFEF4444),
                                    width: 1.8,
                                  ),
                                ),
                              ),
                            ),
                            if (_formError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _formError!,
                                style: DigiMamaTypography.caption(
                                  color: const Color(0xFFFCA5A5),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: _saveEmergencyContact,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFDC2626),
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.save_rounded, size: 18),
                                label: Text(
                                  _editingContactId == null
                                      ? 'Save Emergency Contact'
                                      : 'Update Contact',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    // Bottom 3-Column Feature Strip matching reference
                    Row(
                      children: const [
                        Expanded(
                          child: _SosFeatureBadge(
                            icon: Icons.verified_user_outlined,
                            label: '24/7\nPROTECTION',
                          ),
                        ),
                        Expanded(
                          child: _SosFeatureBadge(
                            icon: Icons.call_rounded,
                            label: 'TAP TO\nCALL',
                          ),
                        ),
                        Expanded(
                          child: _SosFeatureBadge(
                            icon: Icons.lock_outline_rounded,
                            label: 'PRIVATE &\nSECURE',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SosFeatureBadge extends StatelessWidget {
  const _SosFeatureBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: const Color(0xFFEF4444),
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: DigiMamaTypography.overline(
            color: Colors.white.withValues(alpha: 0.82),
          ).copyWith(
            fontSize: 10,
            letterSpacing: 1.0,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
