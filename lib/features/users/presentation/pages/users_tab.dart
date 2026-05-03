import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/user_cubit.dart';
import '../../data/models/user_model.dart';
import '../widgets/user_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';

class UsersTab extends StatelessWidget {
  const UsersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton:
          !isDesktop && MediaQuery.of(context).size.width <= 600
          ? FloatingActionButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const UserDialog(),
              ),
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(
                Icons.person_add_alt_1_rounded,
                color: Colors.white,
              ),
            )
          : null,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 40 : 20,
          vertical: isDesktop ? 60 : 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isDesktop),
            const SizedBox(height: 48),
            Expanded(child: _buildUsersGrid(context, isDesktop)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'إدارة المستخدمين',
                  style: GoogleFonts.cairo(
                    fontSize: ResponsiveUtils.responsiveFontSize(context, 24),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                'التحكم في صلاحيات الوصول وإدارة فريق العمل',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () =>
              showDialog(context: context, builder: (_) => const UserDialog()),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: isDesktop
              ? Text(
                  'إضافة مستخدم جديد',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                )
              : const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildUsersGrid(BuildContext context, bool isDesktop) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        if (state is UserLoading)
          return const Center(child: CircularProgressIndicator());
        if (state is UserLoaded) {
          final users = state.users;
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop
                  ? 3
                  : (MediaQuery.of(context).size.width > 800 ? 2 : 1),
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: isDesktop
                  ? 1.8
                  : (MediaQuery.of(context).size.width > 800 ? 2.0 : 2.6),
            ),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppTheme.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          child: Text(
                            user.fullName.isNotEmpty
                                ? user.fullName[0].toUpperCase()
                                : '?',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primaryColor,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w900,
                                  fontSize: ResponsiveUtils.responsiveFontSize(
                                    context,
                                    16,
                                  ),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                user.email,
                                style: GoogleFonts.cairo(
                                  color: Colors.grey,
                                  fontSize: ResponsiveUtils.responsiveFontSize(
                                    context,
                                    11,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        _buildRoleBadge(user.role),
                        const SizedBox(width: 8),
                        _buildStatusBadge(user.isActive),
                      ],
                    ),
                    const Spacer(),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => UserDialog(initialUser: user),
                          ),
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: Text(
                            'تعديل',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => _confirmToggleStatus(context, user),
                          icon: const Icon(Icons.shield_rounded, size: 16),
                          label: Text(
                            user.isActive ? 'تعطيل' : 'تفعيل',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => _confirmDeleteUser(context, user),
                          icon: const Icon(Icons.delete_rounded, size: 16),
                          label: Text(
                            'حذف',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildRoleBadge(String role) {
    final isAdmin =
        role.toLowerCase() == 'owner' || role.toLowerCase() == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (isAdmin ? AppTheme.primaryColor : Colors.grey).withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        role.toUpperCase(),
        style: GoogleFonts.cairo(
          color: isAdmin ? AppTheme.primaryColor : Colors.grey,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    final color = isActive ? AppTheme.successColor : AppTheme.errorColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        isActive ? 'نشط' : 'موقوف',
        style: GoogleFonts.cairo(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  void _confirmToggleStatus(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          user.isActive ? 'تعطيل المستخدم' : 'تفعيل المستخدم',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
        ),
        content: Text(
          user.isActive
              ? 'هل تريد تعطيل هذا المستخدم؟'
              : 'هل تريد تفعيل هذا المستخدم؟',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<UserCubit>().toggleUserStatus(user.id);
              Navigator.pop(ctx);
            },
            child: Text(
              'تأكيد',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'تأكيد حذف المستخدم',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'هل أنت متأكد من حذف المستخدم ${user.fullName}؟',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () {
              context.read<UserCubit>().deleteUser(user.id);
              Navigator.pop(ctx);
            },
            child: Text(
              'حذف',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
