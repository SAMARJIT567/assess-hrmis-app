import 'package:flutter/material.dart';
import 'package:gmda_hr/controllers/controllers.dart';
import 'package:gmda_hr/providers/providers.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/common/helper.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (context) => ProfileController()..fetchProfile()),
        ChangeNotifierProvider.value(
          value: GlobalMasterDataProvider.instance,
        ),
      ],
      child: const _ProfileScreenContent(),
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProfileController>();
    final masterDataProvider = context.watch<GlobalMasterDataProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return ApiHandleUiWidget(
      apiCallStatus: controller.apiStatus,
      successWidget: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: true,
          backgroundColor: colorScheme.primaryContainer,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Profile Header Section
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.3,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorScheme.onPrimaryContainer
                                  .withValues(alpha: 0.2),
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: colorScheme.primary,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundImage: NetworkImage(
                                  controller.employee?.profilePath != null
                                      ? "${dotenv.env['BASE_URL']}${dotenv.env['AUTH_APP_RESOURCE']}${controller.employee?.profilePath}"
                                      : Helper.getDefaultAvatarUrl(
                                          controller.user?.name,
                                          gender: controller.employee?.gender),
                                ),
                                onBackgroundImageError:
                                    (exception, stackTrace) {
                                  // If profile image fails, it will automatically use the default avatar
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.user?.name ?? 'N/A',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.user?.email ?? 'N/A',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                ),
                      ),
                    ],
                  ),
                ),
              ),

              // Personal Information Section
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(context, 'Personal Information'),
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _buildProfileSection(
                              context: context,
                              title: 'Employee Code',
                              value: controller.employee?.code,
                              icon: Icons.badge,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Full Name',
                              value:
                                  '${controller.employee?.firstName} ${controller.employee?.lastName}',
                              icon: Icons.person,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Date of Birth',
                              value: controller.employee?.dob != null
                                  ? controller.employee!.dob!
                                      .toLocal()
                                      .toString()
                                      .split(' ')[0]
                                  : 'N/A',
                              icon: Icons.cake,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Gender',
                              value: controller.employee?.gender,
                              icon: Icons.people,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle(context, 'Contact Information'),
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _buildProfileSection(
                              context: context,
                              title: 'Mobile Number',
                              value: controller.employee?.mobileNumber,
                              icon: Icons.phone,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Address',
                              value:
                                  '${controller.employee?.presentAddress1 ?? ''}, ${controller.employee?.presentCity ?? ''}',
                              icon: Icons.location_on,
                              isMultiLine: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle(context, 'Work Information'),
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _buildProfileSection(
                              context: context,
                              title: 'Department',
                              value: controller.employee?.departmentId != null
                                  ? masterDataProvider.getDepartmentNameById(
                                      controller.employee!.departmentId!)
                                  : 'N/A',
                              icon: Icons.account_tree_outlined,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Designation',
                              value: controller.employee?.designationId != null
                                  ? masterDataProvider.getDesignationNameById(
                                      controller.employee!.designationId!)
                                  : 'N/A',
                              icon: Icons.badge_outlined,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Joining Date',
                              value: controller.employee?.datetimeOfJoining
                                  ?.toLocal()
                                  .toString()
                                  .split(' ')[0],
                              icon: Icons.calendar_today,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle(context, 'Additional Information'),
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _buildProfileSection(
                              context: context,
                              title: 'Blood Group',
                              value: controller.employee?.bloodGroup,
                              icon: Icons.bloodtype,
                            ),
                            _buildDivider(context),
                            _buildProfileSection(
                              context: context,
                              title: 'Spouse Name',
                              value: controller.employee?.spouseName,
                              icon: Icons.family_restroom,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection({
    required BuildContext context,
    required String title,
    String? value,
    IconData? icon,
    bool isMultiLine = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                if (isMultiLine)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          value ?? 'N/A',
                          style: TextStyle(
                            fontSize: 15,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    value ?? 'N/A',
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.5,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
