import 'package:flutter/material.dart';
import 'package:gmda_hr/controllers/controllers.dart';
import 'package:gmda_hr/common/common.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/ui/widgets/api_handle_ui_widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ProfileScreen extends StatelessWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileController()..fetchProfile(userId),
      child: const _ProfileScreenContent(),
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProfileController>();

    return ApiHandleUiWidget(
      apiCallStatus: controller.apiStatus,
      successWidget: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(
                      "${dotenv.env['BASE_URL']}${dotenv.env['AUTH_APP']}${controller.employee?.profilePath}"),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Name: ${controller.user?.name}',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Email: ${controller.user?.email}',
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              _buildProfileSection(
                title: 'Employee Code',
                value: controller.employee?.code,
              ),
              _buildProfileSection(
                title: 'First Name',
                value: controller.employee?.firstName,
              ),
              _buildProfileSection(
                title: 'Last Name',
                value: controller.employee?.lastName,
              ),
              _buildProfileSection(
                title: 'Date of Birth',
                value:
                    controller.employee?.dob.toLocal().toString().split(' ')[0],
              ),
              _buildProfileSection(
                title: 'Gender',
                value: controller.employee?.gender,
              ),
              _buildProfileSection(
                title: 'Mobile Number',
                value: controller.employee?.mobileNumber,
              ),
              _buildProfileSection(
                title: 'Address',
                value:
                    '${controller.employee?.presentAddress1}, ${controller.employee?.presentCity}',
              ),
              _buildProfileSection(
                title: 'Blood Group',
                value: controller.employee?.bloodGroup,
              ),
              const SizedBox(height: 20),
              Text(
                'More Details',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              _buildProfileSection(
                title: 'Designation',
                value: controller.employee?.appointmentType,
              ),
              _buildProfileSection(
                title: 'Joining Date',
                value: controller.employee?.datetimeOfJoining
                    ?.toLocal()
                    .toString()
                    .split(' ')[0],
              ),
              _buildProfileSection(
                title: 'Spouse Name',
                value: controller.employee?.spouseName,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection({required String title, String? value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Text(
            value ?? 'N/A',
            style: const TextStyle(fontSize: 16, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
