import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../reservations/presentation/cubit/reservation_cubit.dart';
import '../../../reservations/presentation/pages/reservations_tab.dart';
import '../../../reservations/presentation/pages/calendar_tab.dart';
import '../../../reservations/presentation/widgets/add_reservation_dialog.dart';
import '../../../users/presentation/pages/users_tab.dart';
import '../../../finance/presentation/pages/finance_tabs.dart';
import '../../../finance/presentation/widgets/expense_dialog.dart';
import '../../../finance/presentation/widgets/report_dialog.dart';
import '../../../finance/presentation/cubit/finance_cubit.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/responsive_utils.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _NavItem {
  final String id;
  final String section;
  final IconData icon;
  final String title;
  final Widget page;

  const _NavItem({
    required this.id,
    required this.section,
    required this.icon,
    required this.title,
    required this.page,
  });
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          context.go('/login');
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final isOwner =
              authState is Authenticated &&
              authState.user.role.toLowerCase() == 'owner';

          List<_NavItem> navItems = [];
          void goTo(String id) {
            final idx = navItems.indexWhere((item) => item.id == id);
            if (idx != -1) {
              setState(() => _selectedIndex = idx);
            }
          }

          navItems = [
            _NavItem(
              id: 'overview',
              section: 'core',
              icon: Icons.dashboard_customize_rounded,
              title: 'نظرة عامة',
              page: _OverviewTab(
                onViewAllReservations: () => goTo('reservations'),
                onAddBooking: () => showDialog(
                  context: context,
                  builder: (_) => const AddReservationDialog(),
                ),
                onAddExpense: () => showDialog(
                  context: context,
                  builder: (_) => const ExpenseDialog(),
                ),
                onGenerateReport: () => showDialog(
                  context: context,
                  builder: (_) => const ReportDialog(),
                ),
              ),
            ),
            const _NavItem(
              id: 'calendar',
              section: 'core',
              icon: Icons.calendar_today_rounded,
              title: 'التقويم',
              page: CalendarTab(),
            ),
            const _NavItem(
              id: 'reservations',
              section: 'core',
              icon: Icons.book_online_rounded,
              title: 'الحجوزات',
              page: ReservationsTab(),
            ),
            const _NavItem(
              id: 'expenses',
              section: 'finance',
              icon: Icons.account_balance_wallet_rounded,
              title: 'المصروفات',
              page: ExpensesTab(),
            ),
            const _NavItem(
              id: 'capitals',
              section: 'finance',
              icon: Icons.savings_rounded,
              title: 'رأس المال',
              page: CapitalsTab(),
            ),
            const _NavItem(
              id: 'reports',
              section: 'finance',
              icon: Icons.insert_chart_outlined_rounded,
              title: 'التقارير',
              page: ReportsTab(),
            ),
            if (isOwner)
              const _NavItem(
                id: 'users',
                section: 'finance',
                icon: Icons.manage_accounts_rounded,
                title: 'المستخدمين',
                page: UsersTab(),
              ),
          ];

          final activeIndex = _selectedIndex >= navItems.length
              ? 0
              : _selectedIndex;

          return Scaffold(
            extendBodyBehindAppBar: false,
            drawer: isDesktop
                ? null
                : _buildModernDrawer(navItems, activeIndex),
            appBar: isDesktop
                ? null
                : AppBar(
                    title: Text(
                      'واحة الدرعية',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    backgroundColor: Colors.transparent,
                    flexibleSpace: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          color: Theme.of(
                            context,
                          ).scaffoldBackgroundColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
            body: Stack(
              children: [
                // Background Abstract Decoration
                Positioned(
                  top: -100,
                  right: -100,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryColor.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (isDesktop) _buildHighEndSidebar(navItems, activeIndex),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: navItems[activeIndex].page,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModernDrawer(List<_NavItem> items, int selectedIndex) {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: _buildSidebarContent(items, selectedIndex),
    );
  }

  Widget _buildHighEndSidebar(List<_NavItem> items, int selectedIndex) {
    final theme = Theme.of(context);
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          left: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 30,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: _buildSidebarContent(items, selectedIndex),
    );
  }

  Widget _buildSidebarContent(List<_NavItem> items, int selectedIndex) {
    final coreItems = items.where((i) => i.section == 'core').toList();
    final financeItems = items.where((i) => i.section == 'finance').toList();
    return Column(
      children: [
        _buildNavHeader(),
        const SizedBox(height: 10),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('الأساسية'),
                ...coreItems.map(
                  (item) => _buildModernNavItem(
                    items.indexOf(item),
                    item.icon,
                    item.title,
                    selectedIndex,
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionTitle('المالية والإدارة'),
                ...financeItems.map(
                  (item) => _buildModernNavItem(
                    items.indexOf(item),
                    item.icon,
                    item.title,
                    selectedIndex,
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildSidebarFooter(),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 16, bottom: 12, top: 12),
      child: Text(
        title,
        style: GoogleFonts.cairo(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.withValues(alpha: 0.7),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildModernNavItem(
    int index,
    IconData icon,
    String title,
    int selectedIndex,
  ) {
    final isSelected = selectedIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withValues(alpha: 0.8),
                ],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              )
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ListTile(
        onTap: () {
          setState(() => _selectedIndex = index);
          if (MediaQuery.of(context).size.width < 1100) Navigator.pop(context);
        },
        dense: true,
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.grey.shade500,
          size: 22,
        ),
        title: Text(
          title,
          style: GoogleFonts.cairo(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontSize: 15,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildNavHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      child: Row(
        children: [
          Hero(
            tag: 'app_logo',
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryColor, Color(0xFFE5C17B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.landscape_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'واحة الدرعية',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: Theme.of(context).colorScheme.onSurface,
                    height: 1.2,
                  ),
                ),
                Text(
                  'الإصدار الاحترافي',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Column(
        children: [
          _buildThemeToggle(),
          const SizedBox(height: 10),
          ListTile(
            onTap: () => context.read<AuthCubit>().signOut(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: Text(
              'تسجيل الخروج',
              style: GoogleFonts.cairo(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            hoverColor: Colors.redAccent.withValues(alpha: 0.05),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeToggle() {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) {
        final isDark = ThemeController.instance.isDarkMode;
        final theme = Theme.of(context);
        return InkWell(
          onTap: () => ThemeController.instance.setDarkMode(!isDark),
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.primaryColor.withValues(alpha: 0.14)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? AppTheme.primaryColor.withValues(alpha: 0.28)
                    : theme.dividerColor.withValues(alpha: 0.08),
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.primaryColor
                        : AppTheme.primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: isDark ? Colors.white : AppTheme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDark ? 'الوضع الليلي' : 'الوضع النهاري',
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        isDark ? 'مظهر هادئ للعين' : 'مظهر واضح ومضيء',
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isDark,
                  activeThumbColor: AppTheme.primaryColor,
                  onChanged: ThemeController.instance.setDarkMode,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final VoidCallback onViewAllReservations;
  final VoidCallback onAddBooking;
  final VoidCallback onAddExpense;
  final VoidCallback onGenerateReport;

  const _OverviewTab({
    required this.onViewAllReservations,
    required this.onAddBooking,
    required this.onAddExpense,
    required this.onGenerateReport,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    return RefreshIndicator(
      onRefresh: () async {
        context.read<FinanceCubit>().loadFinanceData();
        context.read<ReservationCubit>().loadBookings();
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 40 : 20,
          vertical: isDesktop ? 60 : 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGreeting(context, isDesktop),
            const SizedBox(height: 48),
            _buildPremiumStatsGrid(context, isDesktop),
            const SizedBox(height: 48),
            _buildMainDashboardSections(context),
          ],
        ),
      ),
    );
  }

  Widget _buildGreeting(BuildContext context, bool isDesktop) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmall = screenWidth < 500;

    return Flex(
      direction: isVerySmall ? Axis.vertical : Axis.horizontal,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: isVerySmall
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: isVerySmall ? 0 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'نظرة عامة على النظام',
                style: GoogleFonts.cairo(
                  fontSize: ResponsiveUtils.responsiveFontSize(context, 12),
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                  letterSpacing: 1,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'مرحباً بك في لوحة القيادة 👋',
                  style: GoogleFonts.cairo(
                    fontSize: ResponsiveUtils.responsiveFontSize(context, 26),
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isVerySmall) const SizedBox(height: 20),
        if (!isVerySmall) const SizedBox(width: 16),
        _buildDateCard(context),
      ],
    );
  }

  Widget _buildDateCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            color: AppTheme.primaryColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            DateTime.now().toString().split(' ')[0],
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumStatsGrid(BuildContext context, bool isDesktop) {
    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        if (state is FinanceLoading)
          return const Center(child: CircularProgressIndicator());
        if (state is FinanceLoaded) {
          if (!state.canViewSummary || state.summary == null) {
            return _buildSummaryRestricted(context);
          }
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isDesktop
                ? 3
                : (MediaQuery.of(context).size.width > 700 ? 2 : 1),
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: isDesktop
                ? 1.6
                : (MediaQuery.of(context).size.width > 700 ? 1.8 : 2.2),
            children: [
              _buildGlassStatCard(
                context,
                title: 'إجمالي الإيرادات',
                value: '${state.summary!.totalRevenue.toInt()}',
                icon: Icons.auto_graph_rounded,
                color: AppTheme.successColor,
                trend: '+12%',
              ),
              _buildGlassStatCard(
                context,
                title: 'المصروفات',
                value: '${state.summary!.totalExpenses.toInt()}',
                icon: Icons.payments_outlined,
                color: AppTheme.errorColor,
                trend: '-5%',
              ),
              _buildGlassStatCard(
                context,
                title: 'الصافي المتاح',
                value: '${state.summary!.availableBalance.toInt()}',
                icon: Icons.account_balance_wallet_rounded,
                color: AppTheme.primaryColor,
                trend: '+8%',
              ),
            ],
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildSummaryRestricted(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, color: AppTheme.warningColor),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'ملخص البيانات المالية متاح للمالك فقط.',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String trend,
  }) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: color.withValues(alpha: 0.1), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  trend,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.cairo(
              color: Colors.grey.shade500,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: GoogleFonts.cairo(
                    fontSize: ResponsiveUtils.responsiveFontSize(context, 28),
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'ريال',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainDashboardSections(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 950;

    return Flex(
      direction: isCompact ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: isCompact ? 0 : 2,
          child: _buildRecentBookingsSection(context),
        ),
        if (!isCompact) const SizedBox(width: 32),
        if (isCompact) const SizedBox(height: 32),
        if (screenWidth > 600)
          Expanded(
            flex: isCompact ? 0 : 1,
            child: _buildQuickActionsSection(context),
          ),
      ],
    );
  }

  Widget _buildRecentBookingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر النشاطات والحجوزات',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: onViewAllReservations,
              child: Text(
                'عرض الكل',
                style: GoogleFonts.cairo(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
            ),
          ),
          child: BlocBuilder<ReservationCubit, ReservationState>(
            builder: (context, state) {
              if (state is ReservationLoading) {
                return const Padding(
                  padding: EdgeInsets.all(60),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is ReservationLoaded) {
                final recent = state.bookings.take(5).toList();
                if (recent.isEmpty) {
                  return _buildEmptyState(context);
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.05),
                  ),
                  itemBuilder: (context, index) =>
                      _buildBookingTile(context, recent[index]),
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookingTile(BuildContext context, dynamic booking) {
    final status = _statusArabic(booking.status);
    final statusColor = _statusColor(booking.status);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.person_rounded,
          color: AppTheme.primaryColor,
          size: 20,
        ),
      ),
      title: Text(
        booking.customerName,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(
        'حجز ${booking.bookingType} • ${booking.bookingDate.toString().split(' ')[0]}',
        style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          status,
          style: GoogleFonts.cairo(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _statusArabic(String? status) {
    switch (status) {
      case 'Booked':
        return 'محجوز';
      case 'PartiallyPaid':
        return 'مدفوع جزئياً';
      case 'Paid':
        return 'مدفوع بالكامل';
      case 'Cancelled':
        return 'ملغى';
      default:
        return status ?? '—';
    }
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'Paid':
        return AppTheme.successColor;
      case 'PartiallyPaid':
        return AppTheme.warningColor;
      case 'Cancelled':
        return AppTheme.errorColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إجراءات سريعة',
          style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildQuickActionButton(
          context,
          'إضافة حجز',
          Icons.add_circle_outline_rounded,
          AppTheme.primaryColor,
          onAddBooking,
        ),
        const SizedBox(height: 16),
        _buildQuickActionButton(
          context,
          'تسجيل مصروف',
          Icons.remove_circle_outline_rounded,
          AppTheme.errorColor,
          onAddExpense,
        ),
        const SizedBox(height: 16),
        _buildQuickActionButton(
          context,
          'توليد تقرير',
          Icons.analytics_outlined,
          AppTheme.secondaryColor,
          onGenerateReport,
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: color.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(60.0),
      child: Column(
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد حجوزات حديثة حالياً',
            style: GoogleFonts.cairo(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
