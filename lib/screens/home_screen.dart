import 'package:flutter/material.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/controllers/controllers.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/providers/master_data_provider.dart';
import 'package:gmda_hr/screens/screens.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:pretty_logger/pretty_logger.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/routes/routes.dart';

class HomeScreen extends StatelessWidget {
  final User? initialUser;

  const HomeScreen({
    super.key,
    this.initialUser,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => HomeController()..setInitialUser(initialUser)),
        ChangeNotifierProvider(create: (context) => MasterDataProvider()..fetchMasterData()),
      ],
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final masterDataProvider = context.watch<MasterDataProvider>();

    // Handle empty state (no session) by navigating to login
    if (controller.apiStatus == ApiCallStatus.empty ||
        controller.apiStatus == ApiCallStatus.error ||
        controller.apiStatus == ApiCallStatus.networkError) {
      PLog.info("IM here");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToLogin(context);
      });
      return const LoadingWidget();
    }

    // Show loading widget if user is null but status is not empty
    if (controller.user == null) {
      return const LoadingWidget();
    }

    // Wait for master data to be fetched
    if (masterDataProvider.isLoading) {
      return const LoadingWidget();
    }

    // Handle master data fetch error
    if (masterDataProvider.error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Failed to load master data', 
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  masterDataProvider.fetchMasterData();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return ApiHandleUiWidget(
      apiCallStatus: controller.apiStatus,
      successWidget: Scaffold(
        appBar: _buildAppBar(context, controller),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context, controller.user!),
              _buildEmployeeInfo(context, controller.user!),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, HomeController controller) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppBar(
      title: const Text('Dashboard'),
      centerTitle: true,
      backgroundColor: colorScheme.primaryContainer,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
          onPressed: () async {
            final result = await controller.logout();
            if (context.mounted) {
              showCustomSnackBar(context, result.message, result.success);
              if (result.success) {
                _navigateToLogin(context);
              }
            }
          },
        ),
      ],
    );
  }

  void _navigateToLogin(BuildContext context) {
    Navigator.pushReplacement(
      context,
      FadePageRoute(
        page: const LoginScreen(),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, User user) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: colorScheme.primary,
            child: Text(
              user.name[0].toUpperCase(),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: colorScheme.onPrimary,
                  ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Welcome back,',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
          ),
          Text(
            user.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeInfo(BuildContext context, User user) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Employee Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          UserInfoCard(
            icon: Icons.badge_outlined,
            title: 'Employee Code',
            value: user.empCode,
          ),
          // const SizedBox(height: 12),
          UserInfoCard(
            icon: Icons.email_outlined,
            title: 'Email',
            value: user.email,
          ),
          const SizedBox(height: 16), // Add some space before the button
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Helper.navigateWithFadeTransition(
                  context,
                  AppRoutes.profile,
                  null,
                );
              },
              child: const Text('View More'),
            ),
          ),
          const SizedBox(height: 24),
          _buildQuickActions(context),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withOpacity(0.3),
          child: ListTile(
            leading: Icon(
              Icons.event_available_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Leave Management'),
            subtitle: const Text('Apply for leave or check status'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Helper.navigateWithFadeTransition(
              context,
              AppRoutes.leave,
              null,
            ),
          ),
        ),
        Card(
          elevation: 0,
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withOpacity(0.3),
          child: ListTile(
            leading: Icon(
              Icons.location_on_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Zone Map'),
            subtitle: const Text('View your current location and zones'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Helper.navigateWithFadeTransition(
              context,
              AppRoutes.zoneMap,
              null,
            ),
          ),
        ),
        Card(
          elevation: 0,
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withOpacity(0.3),
          child: ListTile(
            leading: Icon(
              Icons.access_time_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Attendance'),
            subtitle: const Text('View your attendence data here.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Helper.navigateWithFadeTransition(
              context,
              AppRoutes.attendance,
              null,
            ),
          ),
        ),
      ],
    );
  }
}
