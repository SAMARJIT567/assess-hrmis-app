import 'package:flutter/material.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:pretty_logger/pretty_logger.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/controllers/controllers.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/providers/providers.dart';
import 'package:gmda_hr/screens/screens.dart';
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
        ChangeNotifierProvider(
            create: (context) => HomeController()..setInitialUser(initialUser)),
        ChangeNotifierProvider.value(
          value: GlobalMasterDataProvider.instance,
        ),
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
    final masterDataProvider = context.watch<GlobalMasterDataProvider>();

    if (controller.apiStatus == ApiCallStatus.empty ||
        controller.apiStatus == ApiCallStatus.error ||
        controller.apiStatus == ApiCallStatus.networkError) {
      PLog.info("IM here");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToLogin(context);
      });
      return const LoadingWidget();
    }

    if (controller.user == null) {
      return const LoadingWidget();
    }

    if (masterDataProvider.isLoading) {
      return const LoadingWidget();
    }

    if (masterDataProvider.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        masterDataProvider.fetchMasterData();
      });
      return const LoadingWidget();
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
        IconButton(
          icon: const Icon(Icons.settings),
          tooltip: 'Settings',
          onPressed: () => Helper.navigateWithFadeTransition(
            context,
            AppRoutes.settings,
            null,
          ),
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
          // const SizedBox(height: 16),
          // Text(
          //   'Employee Information',
          //   style: Theme.of(context).textTheme.titleLarge?.copyWith(
          //         fontWeight: FontWeight.bold,
          //       ),
          // ),
          // const SizedBox(height: 16),
          // UserInfoCard(
          //   icon: Icons.badge_outlined,
          //   title: 'Employee Code',
          //   value: user.empCode,
          // ),
          // UserInfoCard(
          //   icon: Icons.email_outlined,
          //   title: 'Email',
          //   value: user.email,
          // ),
          // const SizedBox(height: 16),
          // Align(
          //   alignment: Alignment.centerRight,
          //   child: TextButton(
          //     onPressed: () {
          //       Helper.navigateWithFadeTransition(
          //         context,
          //         AppRoutes.profile,
          //         null,
          //       );
          //     },
          //     child: const Text('View More'),
          //   ),
          // ),
          const SizedBox(height: 24),
          _buildQuickActions(context),
        ],
      ),
    );
  }

  bool _isWithinAllowedTimeFrame(BuildContext context)=> true; 
  
  //   final controller = context.read<HomeController>();
    
  //   final now = DateTime.now();
  //   final currentHour = now.hour;
  //   final currentMinute = now.minute;
    
  //   // Check morning time
  //   final morningStart = controller.attendanceTime!.morning[0].startTime.split(':');
  //   final morningEnd = controller.attendanceTime!.morning[0].endTime.split(':');
    
  //   // Check evening time
  //   final eveningStart = controller.attendanceTime!.evening[0].startTime.split(':');
  //   final eveningEnd = controller.attendanceTime!.evening[0].endTime.split(':');

  //   bool isInMorningTime = _isTimeInRange(
  //     currentHour,
  //     currentMinute,
  //     int.parse(morningStart[0]),
  //     int.parse(morningStart[1]),
  //     int.parse(morningEnd[0]),
  //     int.parse(morningEnd[1]),
  //   );

  //   bool isInEveningTime = _isTimeInRange(
  //     currentHour,
  //     currentMinute,
  //     int.parse(eveningStart[0]),
  //     int.parse(eveningStart[1]),
  //     int.parse(eveningEnd[0]),
  //     int.parse(eveningEnd[1]),
  //   );

  //   return isInMorningTime || isInEveningTime;
  // }

  // bool _isTimeInRange(int currentHour, int currentMinute, int startHour, int startMinute, int endHour, int endMinute) {
  //   final currentTimeInMinutes = currentHour * 60 + currentMinute;
  //   final startTimeInMinutes = startHour * 60 + startMinute;
  //   final endTimeInMinutes = endHour * 60 + endMinute;
    
  //   return currentTimeInMinutes >= startTimeInMinutes && 
  //          currentTimeInMinutes <= endTimeInMinutes;
  // }


  Widget _buildQuickActions(BuildContext context) {
    final isZoneMapAvailable = _isWithinAllowedTimeFrame(context);
    final controller = context.read<HomeController>();
    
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
          child: AbsorbPointer(
            absorbing: !isZoneMapAvailable,
            child: Tooltip(
              message: isZoneMapAvailable 
                  ? 'View your current location and zones'
                  : 'Mark Attendance is only available between ${controller.attendanceTime?.morning[0].startTime} - ${controller.attendanceTime?.morning[0].endTime} and ${controller.attendanceTime?.evening[0].startTime} - ${controller.attendanceTime?.evening[0].endTime}',
              child: ListTile(
                leading: Icon(
                  Icons.location_on_outlined,
                  color: isZoneMapAvailable 
                      ? Theme.of(context).colorScheme.primary 
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                ),
                title: Text(
                  'Mark Attendance',
                  style: TextStyle(
                    color: isZoneMapAvailable 
                        ? null 
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                  ),
                ),
                subtitle: Text(
                  isZoneMapAvailable 
                      ? 'View your current location and zones' 
                      : 'Available ${controller.attendanceTime?.morning[0].startTime} - ${controller.attendanceTime?.morning[0].endTime} and ${controller.attendanceTime?.evening[0].startTime} - ${controller.attendanceTime?.evening[0].endTime}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: isZoneMapAvailable
                    ? () => Helper.navigateWithFadeTransition(
                          context,
                          AppRoutes.zoneMap,
                          null,
                        )
                    : null,
              ),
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
            title: const Text('View Attendance'),
            subtitle: const Text('View your attendance data here.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Helper.navigateWithFadeTransition(
              context,
              AppRoutes.attendance,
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
              Icons.receipt_long_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('View Payslip'),
            subtitle: const Text('View your Payslip data here.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Helper.navigateWithFadeTransition(
              context,
              AppRoutes.payslip,
              null,
            ),
          ),
        ),        
      ],
    );
  }
}
