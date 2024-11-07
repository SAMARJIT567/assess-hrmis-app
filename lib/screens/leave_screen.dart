import 'package:flutter/material.dart';
import 'package:gmda_hr/controllers/leave_controller.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:provider/provider.dart';

class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LeaveController()..fetchLeaves(),
      child: const _LeaveScreenContent(),
    );
  }
}

class _LeaveScreenContent extends StatelessWidget {
  const _LeaveScreenContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LeaveController>();

    return ApiHandleUiWidget(
      apiCallStatus: controller.apiStatus,
      successWidget: Scaffold(
        appBar: AppBar(
          title: const Text('Leave Management'),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        ),
        body: Column(
          children: [
            _buildLeaveAvailability(context, controller),
            _buildLeaveRequestButton(context),
            Expanded(
              child: _buildLeaveList(context, controller),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveAvailability(
      BuildContext context, LeaveController controller) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Leaves',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.leaveAvailability.length,
              itemBuilder: (context, index) {
                final availability = controller.leaveAvailability[index];
                final leaveType = controller.leaveTypes
                    .firstWhere((type) => type.id == availability.leaveTypeId);
                final availableCount =
                    availability.availableCount - availability.usedCount;

                return Card(
                  margin: const EdgeInsets.only(right: 16),
                  child: Container(
                    width: 160,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          leaveType.name,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Text(
                          'Available: $availableCount',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'Total: ${availability.availableCount}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          'Used: ${availability.usedCount}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveRequestButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: FilledButton(
        onPressed: () => _showLeaveRequestDialog(context),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text('Request Leave'),
      ),
    );
  }

  Widget _buildLeaveList(BuildContext context, LeaveController controller) {
    if (controller.leaves.isEmpty) {
      return const Center(
        child: Text('No leave requests found'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: controller.leaves.length,
      itemBuilder: (context, index) {
        final leave = controller.leaves[index];
        return Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          margin: const EdgeInsets.only(bottom: 16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        controller.leaveTypes
                            .firstWhere((type) => type.id == leave.leaveTypeId)
                            .name,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(context, leave.status)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getStatusColor(context, leave.status),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        leave.status,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _getStatusColor(context, leave.status),
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'From: ${leave.fromDate.toString().split(' ')[0]} To: ${leave.toDate.toString().split(' ')[0]}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (leave.reason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Reason: ${leave.reason}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'Approved':
        return Theme.of(context).colorScheme.tertiary;
      case 'rejected':
        return Theme.of(context).colorScheme.error;
      case 'Submited':
        return Theme.of(context).colorScheme.secondary;
      case 'cancelled':
        return Theme.of(context).colorScheme.error.withOpacity(0.7);
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  Future<void> _showLeaveRequestDialog(BuildContext context) async {
    // Implementation for leave request dialog
    // This will be implemented in the next part
  }
}
