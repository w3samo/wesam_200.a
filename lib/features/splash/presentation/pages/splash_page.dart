import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/localization/locale_cubit.dart';
import 'package:tenders_platform/core/utils/storage.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final Storage _storage = Storage();
  final ScrollController _pageScrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {
    'home': GlobalKey(),
    'how': GlobalKey(),
    'features': GlobalKey(),
    'audience': GlobalKey(),
    'vision': GlobalKey(),
    'about': GlobalKey(),
    'terms': GlobalKey(),
    'privacy': GlobalKey(),
    'faq': GlobalKey(),
    'testimonials': GlobalKey(),
    'security': GlobalKey(),
    'contact': GlobalKey(),
    'footer': GlobalKey(),
  };

  bool _isCheckingSession = true;

  @override
  void initState() {
    super.initState();
    _checkSessionAndRedirect();
  }

  Future<void> _checkSessionAndRedirect() async {
    try {
      final token = await _storage.getToken();
      final userType = await _storage.getUserType();

      if (!mounted) return;

      if (token != null && userType == 'company') {
        context.go('/company/dashboard');
        return;
      }
      if (token != null && userType == 'provider') {
        context.go('/provider/dashboard');
        return;
      }
      if (token != null && userType == 'admin') {
        context.go('/admin');
        return;
      }
    } catch (_) {
      // Keep landing page visible on error.
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingSession = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _pageScrollController.dispose();
    super.dispose();
  }

  List<({String id, String labelEn, String labelAr})> get _menuItems => const [
        (id: 'home', labelEn: 'Home', labelAr: 'الرئيسية'),
        (id: 'how', labelEn: 'How It Works', labelAr: 'كيف يعمل'),
        (id: 'features', labelEn: 'Features', labelAr: 'المزايا'),
        (id: 'audience', labelEn: 'Who Is It For', labelAr: 'لمن المنصة'),
        (id: 'about', labelEn: 'About', labelAr: 'من نحن'),
        (id: 'faq', labelEn: 'FAQ', labelAr: 'الأسئلة'),
        (id: 'contact', labelEn: 'Contact', labelAr: 'تواصل'),
      ];

  void _scrollToSection(String id) {
    final key = _sectionKeys[id];
    final sectionContext = key?.currentContext;
    if (sectionContext == null) return;
    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      alignment: 0.02,
    );
  }

  Widget _sectionAnchor(String id, Widget child) {
    return KeyedSubtree(key: _sectionKeys[id], child: child);
  }

  Future<void> _openMenuSheet(bool isArabic) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: _menuItems
                .map(
                  (item) => ListTile(
                    dense: true,
                    title: Text(isArabic ? item.labelAr : item.labelEn),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                    onTap: () {
                      Navigator.of(context).pop();
                      _scrollToSection(item.id);
                    },
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (_isCheckingSession) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body:
            Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFF4F8FF),
                    Color(0xFFEAF2FF),
                    Color(0xFFF8FBFF)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned(
            top: -70,
            left: -30,
            child: _bgCircle(220, AppColors.primary.withValues(alpha: 0.12)),
          ),
          Positioned(
            top: 210,
            right: -60,
            child: _bgCircle(170, AppColors.secondary.withValues(alpha: 0.12)),
          ),
          Positioned(
            bottom: -90,
            left: -50,
            child:
                _bgCircle(230, AppColors.primaryLight.withValues(alpha: 0.12)),
          ),
          SafeArea(
            child: BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                final isArabic = locale.languageCode == 'ar';
                return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                  child: Column(
                    children: [
                      _headerBar(isArabic, screenWidth),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Scrollbar(
                          controller: _pageScrollController,
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            controller: _pageScrollController,
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 1080),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _sectionAnchor(
                                        'home', _heroSection(isArabic)),
                                    const SizedBox(height: 14),
                                    _sectionAnchor(
                                        'how', _howItWorksSection(isArabic)),
                                    _sectionAnchor('features',
                                        _whyBridgeHubSection(isArabic)),
                                    _sectionAnchor(
                                        'audience', _audienceSection(isArabic)),
                                    _sectionAnchor(
                                        'vision', _visionSection(isArabic)),
                                    _sectionAnchor(
                                        'about', _aboutUsSection(isArabic)),
                                    _sectionAnchor(
                                        'terms', _termsSection(isArabic)),
                                    _sectionAnchor(
                                        'privacy', _privacySection(isArabic)),
                                    _sectionAnchor(
                                        'faq', _faqSection(isArabic)),
                                    _sectionAnchor('testimonials',
                                        _testimonialsSection(isArabic)),
                                    _sectionAnchor(
                                        'security', _securitySection(isArabic)),
                                    _sectionAnchor(
                                        'contact', _finalCtaSection(isArabic)),
                                    _sectionAnchor(
                                        'footer', _footerSection(isArabic)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerBar(bool isArabic, double screenWidth) {
    final showInlineMenu = screenWidth >= 700;
    final showBurgerMenu = screenWidth < 700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE8FF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.hub_rounded,
                      color: AppColors.primary, size: 24),
                ),
              ],
            ),
          ),
          if (showInlineMenu)
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _menuItems
                      .map(
                        (item) => _menuChip(
                          isArabic ? item.labelAr : item.labelEn,
                          () => _scrollToSection(item.id),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Row(
            children: [
              _languageChip(
                'العربية',
                isArabic,
                () => context.read<LocaleCubit>().changeLocale('ar'),
              ),
              const SizedBox(width: 6),
              _languageChip(
                'EN',
                !isArabic,
                () => context.read<LocaleCubit>().changeLocale('en'),
              ),
              const SizedBox(width: 4),
              if (showBurgerMenu)
                IconButton(
                  onPressed: () => _openMenuSheet(isArabic),
                  icon: const Icon(Icons.menu_rounded,
                      color: AppColors.primaryDark),
                  tooltip: isArabic ? 'القائمة' : 'Menu',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.white,
                    side: const BorderSide(color: Color(0xFFE3EBFF)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuChip(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE3EBFF)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _heroSection(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF5F9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.white),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 158,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  isArabic
                      ? 'مرحباً بك في BridgeHub بوابتك الذكية للخدمات والفرص'
                      : 'Welcome to BridgeHub Your gateway to services and opportunities',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Image.asset(
            'assets/images/logo.png',
            width: 100,
            height: 100,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.hub_rounded,
                color: AppColors.primary, size: 56),
          ),
          const SizedBox(height: 16),
          Text(
            isArabic
                ? 'BridgeHub — حيث تلتقي الخدمات بالفرص'
                : 'BridgeHub — Where Services Meet Opportunities',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go('/register'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 8),
                textStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isArabic ? 'ابدأ الآن' : 'Start Now'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go('/login'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                foregroundColor: AppColors.primaryDark,
                side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    width: 1.2),
                padding: const EdgeInsets.symmetric(vertical: 8),
                backgroundColor: AppColors.white.withValues(alpha: 0.86),
                textStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isArabic ? 'سجّل الآن' : 'Register Now'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go('/register?type=company'),
              icon: const Icon(Icons.search_rounded, size: 18),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                foregroundColor: AppColors.primaryDark,
                side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    width: 1.2),
                padding: const EdgeInsets.symmetric(vertical: 8),
                backgroundColor: AppColors.white.withValues(alpha: 0.86),
                textStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              label: Text(isArabic ? 'ابحث عن خدمة' : 'Search for a Service'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _howItWorksSection(bool isArabic) {
    final steps = isArabic
        ? const [
            (
              '1) إنشاء حساب',
              'أنشئ حسابك بسهولة سواء كنت طالب خدمة أو مزود خدمة خلال دقائق.'
            ),
            (
              '2) نشر الطلب أو عرض الخدمة',
              'طالب الخدمة يضيف الطلب والتفاصيل والميزانية، والمزود يعرض خدماته.'
            ),
            (
              '3) التوافق والتواصل',
              'النظام يربط الطرفين بحسب التخصص والاحتياج مع إمكانية التواصل المباشر.'
            ),
            (
              '4) تنفيذ العمل وتقييم التجربة',
              'بعد الانتهاء يمكن للطرفين تقييم التجربة لضمان جودة أعلى وشفافية أكبر.'
            ),
          ]
        : const [
            (
              '1) Create Account',
              'Create your account in minutes as a service seeker or service provider.'
            ),
            (
              '2) Post Request or Offer',
              'Service seekers publish needs and service providers showcase services.'
            ),
            (
              '3) Match and Communicate',
              'The platform matches both sides by needs and specialization.'
            ),
            (
              '4) Deliver and Rate',
              'Complete work and rate the experience for better quality.'
            ),
          ];

    return _sectionCard(
      icon: Icons.settings_outlined,
      title: isArabic ? 'كيف تعمل المنصة' : 'How It Works',
      child: Column(
        children: steps
            .map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE3EBFF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.$1,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.$2,
                        style: TextStyle(
                            color: AppColors.gray.withValues(alpha: 0.9),
                            height: 1.55),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _whyBridgeHubSection(bool isArabic) {
    final items = isArabic
        ? const [
            'منصة موثوقة وآمنة',
            'سهولة العثور على الخدمات',
            'نظام تقييمات حقيقي',
            'توفير الوقت والجهد',
            'إدارة الطلبات من مكان واحد',
            'تجربة استخدام حديثة وسريعة',
          ]
        : const [
            'Trusted and secure platform',
            'Easy service discovery',
            'Real rating system',
            'Saves time and effort',
            'Manage requests in one place',
            'Fast and modern experience',
          ];

    return _sectionCard(
      icon: Icons.star_border_rounded,
      title: isArabic ? 'لماذا BridgeHub؟' : 'Why BridgeHub?',
      child: Column(children: items.map(_bulletLine).toList()),
    );
  }

  Widget _audienceSection(bool isArabic) {
    return _sectionCard(
      icon: Icons.groups_outlined,
      title: isArabic ? 'لمن هذه المنصة؟' : 'Who Is This Platform For?',
      child: Column(
        children: [
          _audienceCard(
            icon: Icons.business_center_outlined,
            title: isArabic ? 'طالبي الخدمات' : 'Service Seekers',
            desc: isArabic
                ? 'ابحث عن محترفين لتنفيذ أعمالك بسرعة وكفاءة.'
                : 'Find professionals to complete your work quickly and efficiently.',
          ),
          const SizedBox(height: 10),
          _audienceCard(
            icon: Icons.build_circle_outlined,
            title: isArabic ? 'مزوّدي الخدمات' : 'Service Providers',
            desc: isArabic
                ? 'وسّع نطاق عملك واحصل على فرص جديدة باستمرار.'
                : 'Expand your business and get new opportunities continuously.',
          ),
        ],
      ),
    );
  }

  Widget _visionSection(bool isArabic) {
    return _sectionCard(
      icon: Icons.rocket_launch_outlined,
      title: isArabic ? 'رؤيتنا' : 'Our Vision',
      child: Text(
        isArabic
            ? 'نسعى في BridgeHub إلى بناء بيئة رقمية تربط المهارات بالفرص وتُسهل التعاون باحترافية عبر منصة موثوقة وحديثة.'
            : 'At BridgeHub, we aim to build a digital environment that connects skills with opportunities for individuals and businesses.',
        style: TextStyle(
            color: AppColors.gray.withValues(alpha: 0.92), height: 1.7),
      ),
    );
  }

  Widget _aboutUsSection(bool isArabic) {
    return _sectionCard(
      icon: Icons.person_outline_rounded,
      title: isArabic ? 'من نحن' : 'About Us',
      child: Text(
        isArabic
            ? 'BridgeHub منصة رقمية تُسهّل الوصول إلى الخدمات وتربط أصحاب المهارات بمن يبحثون عن حلول عملية بطريقة ذكية وآمنة.'
            : 'BridgeHub is a digital platform that simplifies access to services and connects skilled professionals with people seeking practical solutions.',
        style: TextStyle(
            color: AppColors.gray.withValues(alpha: 0.92), height: 1.7),
      ),
    );
  }

  Widget _termsSection(bool isArabic) {
    final terms = isArabic
        ? const [
            'استخدام المنصة يعني الموافقة على السياسات والقوانين المعمول بها.',
            'المستخدم مسؤول عن صحة البيانات وسرية معلومات الدخول.',
            'BridgeHub يعمل كوسيط رقمي بين طرفي الخدمة.',
            'يُمنع أي استخدام غير قانوني أو مسيء أو احتيالي.',
            'يجب أن تكون التقييمات صادقة وتعكس تجربة حقيقية.',
            'يحق للإدارة تعليق الحسابات المخالفة.',
          ]
        : const [
            'Platform use means accepting all applicable policies and laws.',
            'Users are responsible for account data accuracy and credential privacy.',
            'BridgeHub acts as a digital intermediary between both sides.',
            'Illegal, abusive, or fraudulent activity is prohibited.',
            'Ratings should be honest and based on real experience.',
            'Management may suspend or delete violating accounts.',
          ];

    return _sectionCard(
      icon: Icons.gavel_rounded,
      title: isArabic ? 'الشروط والأحكام' : 'Terms & Conditions',
      child: Column(children: terms.map(_bulletLine).toList()),
    );
  }

  Widget _privacySection(bool isArabic) {
    final items = isArabic
        ? const [
            'جمع البيانات: نجمع البيانات الأساسية اللازمة لإنشاء الحساب وتحسين تجربة المستخدم.',
            'استخدام المعلومات: لتشغيل المنصة وتحسين الأداء وتسهيل التواصل وتعزيز الأمان.',
            'حماية البيانات: نلتزم بإجراءات أمنية مناسبة لحماية بيانات المستخدمين.',
            'مشاركة البيانات: لا يتم بيع البيانات لأطراف خارجية إلا للضرورة القانونية أو التشغيلية.',
            'ملفات تعريف الارتباط: قد نستخدم الكوكيز لتحسين التجربة وتحليل الاستخدام.',
          ]
        : const [
            'Data collection: We collect essential account and usage data.',
            'Usage: To run the platform, improve performance, and secure interactions.',
            'Protection: Appropriate technical and organizational safeguards are applied.',
            'Sharing: No selling of data; sharing only for legal/operational necessity.',
            'Cookies: We may use cookies for analytics and better experience.',
          ];

    return _sectionCard(
      icon: Icons.privacy_tip_outlined,
      title: isArabic ? 'سياسة الخصوصية' : 'Privacy Policy',
      child: Column(children: items.map(_bulletLine).toList()),
    );
  }

  Widget _faqSection(bool isArabic) {
    final faqs = isArabic
        ? const [
            (
              'كيف أبدأ؟',
              'اختر نوع حسابك ثم أكمل التسجيل، وبعدها يمكنك نشر طلب أو عرض خدمة مباشرة.'
            ),
            ('هل التسجيل مجاني؟', 'نعم، التسجيل مجاني حالياً لكلا الطرفين.'),
            (
              'كيف يتم اختيار مزود الخدمة؟',
              'يتم بناءً على التخصص والتقييمات وسرعة التفاعل مع الطلب.'
            ),
            (
              'هل يوجد نظام تقييم؟',
              'نعم، يوجد نظام تقييم متبادل بعد انتهاء الخدمة.'
            ),
          ]
        : const [
            (
              'How do I start?',
              'Choose your account type and complete registration.'
            ),
            ('Is registration free?', 'Yes, registration is currently free.'),
            (
              'How is a service provider selected?',
              'Based on specialization, ratings, and responsiveness.'
            ),
            (
              'Is there a rating system?',
              'Yes, both sides can rate after service completion.'
            ),
          ];

    return _sectionCard(
      icon: Icons.help_outline_rounded,
      title: isArabic ? 'الأسئلة الشائعة' : 'FAQ',
      child: Column(
        children: faqs
            .map(
              (f) => Card(
                elevation: 0,
                color: const Color(0xFFF7FAFF),
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE3EBFF)),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  title: Text(f.$1,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  children: [
                    Text(
                      f.$2,
                      style: TextStyle(
                          color: AppColors.gray.withValues(alpha: 0.9),
                          height: 1.55),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _testimonialsSection(bool isArabic) {
    final testimonials = isArabic
        ? const [
            (
              'سارة - طالبة خدمة',
              'وجدت مزود خدمة مناسب خلال وقت قصير، وكانت التجربة ممتازة.'
            ),
            (
              'محمود - مزود خدمة',
              'BridgeHub ساعدني أصل لعملاء جدد بشكل أسرع ومنظّم.'
            ),
          ]
        : const [
            (
              'Sara - Service Seeker',
              'I found the right service provider quickly and smoothly.'
            ),
            (
              'Mahmoud - Service Provider',
              'BridgeHub helped me reach new clients in an organized way.'
            ),
          ];

    return _sectionCard(
      icon: Icons.rate_review_outlined,
      title: isArabic ? 'آراء المستخدمين' : 'Testimonials',
      child: Column(
        children: testimonials
            .map(
              (t) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE3EBFF)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${t.$2}"',
                      style: TextStyle(
                          color: AppColors.gray.withValues(alpha: 0.9),
                          height: 1.55),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _securitySection(bool isArabic) {
    final items = isArabic
        ? const [
            (Icons.shield_outlined, 'حماية البيانات'),
            (Icons.verified_user_outlined, 'تقييمات موثوقة'),
            (Icons.support_agent_outlined, 'دعم فني'),
          ]
        : const [
            (Icons.shield_outlined, 'Data Protection'),
            (Icons.verified_user_outlined, 'Trusted Ratings'),
            (Icons.support_agent_outlined, 'Technical Support'),
          ];

    return _sectionCard(
      icon: Icons.security_outlined,
      title: isArabic ? 'الأمان والثقة' : 'Security & Trust',
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items
            .map(
              (i) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE3EBFF)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(i.$1, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(i.$2,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _finalCtaSection(bool isArabic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic
                ? 'ابدأ رحلتك الآن مع BridgeHub واحصل على فرص وخدمات بدون تعقيد.'
                : 'Start your journey with BridgeHub and access opportunities without complexity.',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.go('/register'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(isArabic ? 'ابدأ الآن' : 'Get Started'),
          ),
        ],
      ),
    );
  }

  Widget _footerSection(bool isArabic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE8FF)),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: _menuItems
                .map(
                  (item) => InkWell(
                    onTap: () => _scrollToSection(item.id),
                    child: Text(
                      isArabic ? item.labelAr : item.labelEn,
                      style: TextStyle(
                          color: AppColors.gray.withValues(alpha: 0.9)),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Text(
            '© BridgeHub 2026',
            style: TextStyle(
                color: AppColors.gray.withValues(alpha: 0.75), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
      {required IconData icon, required String title, required Widget child}) {
    final isCompact = MediaQuery.of(context).size.width < 700;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(isCompact ? 14 : 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFDFEFFFF), Color(0xF8FBFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDE8FF)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryDark, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isCompact ? 16 : 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _audienceCard(
      {required IconData icon, required String title, required String desc}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3EBFF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark),
                ),
                const SizedBox(height: 4),
                Text(desc,
                    style: TextStyle(
                        color: AppColors.gray.withValues(alpha: 0.9),
                        height: 1.55)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bulletLine(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 3),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 12, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: AppColors.gray.withValues(alpha: 0.92)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageChip(String title, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.white.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.lightGray),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.gray,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _bgCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
