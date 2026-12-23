import 'package:flutter/material.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:gmda_hr/controllers/controllers.dart';
import 'package:gmda_hr/models/models.dart';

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
          if (controller.leaveAvailability.isEmpty)
            Center(
              child: Text(
                'No leave available',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            )
          else
            SizedBox(
              height: 170,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.leaveAvailability.length,
                // itemBuilder: (context, index) {
                //   final availability = controller.leaveAvailability[index];
                //   final leaveType = controller.leaveTypes.firstWhere(
                //       (type) => type.id == availability.leaveTypeId);
                //   final availableCount =
                //       availability.availableCount - availability.usedCount;

                //   return Card(
                //     margin: const EdgeInsets.only(right: 16),
                //     child: ConstrainedBox(
                //       constraints: const BoxConstraints(
                //         minWidth: 180,
                //         maxWidth: 180,
                //         minHeight: 130,
                //       ),
                //       child: Padding(
                //         padding: const EdgeInsets.symmetric(
                //             horizontal: 12, vertical: 10),
                //         child: Column(
                //           crossAxisAlignment: CrossAxisAlignment.start,
                //           mainAxisSize: MainAxisSize.min,
                //           children: [
                //             Text(
                //               leaveType.name,
                //               style: Theme.of(context)
                //                   .textTheme
                //                   .titleSmall
                //                   ?.copyWith(
                //                     fontWeight: FontWeight.w600,
                //                   ),
                //               maxLines: 2,
                //               overflow: TextOverflow.ellipsis,
                //             ),
                //             const SizedBox(height: 8),
                //             Column(
                //               crossAxisAlignment: CrossAxisAlignment.start,
                //               children: [
                //                 Text(
                //                   'Available: $availableCount',
                //                   style: Theme.of(context)
                //                       .textTheme
                //                       .bodyMedium
                //                       ?.copyWith(
                //                         color: Theme.of(context)
                //                             .colorScheme
                //                             .primary,
                //                         fontWeight: FontWeight.bold,
                //                       ),
                //                 ),
                //                 Text(
                //                   'Total: ${availability.availableCount}',
                //                   style: Theme.of(context).textTheme.bodySmall,
                //                 ),
                //                 Text(
                //                   'Used: ${availability.usedCount}',
                //                   style: Theme.of(context)
                //                       .textTheme
                //                       .bodySmall
                //                       ?.copyWith(
                //                         color:
                //                             Theme.of(context).colorScheme.error,
                //                       ),
                //                 ),
                //               ],
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   );
                // },
                itemBuilder: (context, index) {
                  final availability =
                      controller.leaveAvailability[index];

                  final availableCount =
                      availability.availableCount -
                      availability.usedCount;

                  return Card(
                    margin: const EdgeInsets.only(right: 16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 180,
                        maxWidth: 180,
                        minHeight: 130,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            Text(
                              availability.leaveTypeName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Available: $availableCount',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),

                            Text(
                              'Total: ${availability.availableCount}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall,
                            ),

                            Text(
                              'Used: ${availability.usedCount}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .error,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }               
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLeaveRequestButton(BuildContext context) {
    final controller = context.watch<LeaveController>();
    final bool isDisabled = controller.leaveAvailability.isEmpty;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: FilledButton(
        onPressed: isDisabled ? null : () => _showLeaveRequestDialog(context),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          isDisabled ? 'No Leave Available' : 'Request Leave',
        ),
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
      // itemBuilder: (context, index) {
      //   final leave = controller.leaves[index];
      //   return Card(
      //     elevation: 0,
      //     color: Theme.of(context)
      //         .colorScheme
      //         .surfaceContainerHighest
      //         .withOpacity(0.3),
      //     margin: const EdgeInsets.only(bottom: 16.0),
      //     child: InkWell(
      //       onTap: () => _showLeaveDetailsDialog(context, leave, controller),
      //       child: Padding(
      //         padding: const EdgeInsets.all(16.0),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Row(
      //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //               children: [
      //                 Expanded(
      //                   child: Text(
      //                     controller.leaveTypes
      //                         .firstWhere(
      //                             (type) => type.id == leave.leaveTypeId)
      //                         .name,
      //                     style:
      //                         Theme.of(context).textTheme.titleMedium?.copyWith(
      //                               fontWeight: FontWeight.bold,
      //                             ),
      //                   ),
      //                 ),
      //                 Container(
      //                   padding: const EdgeInsets.symmetric(
      //                       horizontal: 8, vertical: 4),
      //                   decoration: BoxDecoration(
      //                     color: _getStatusColor(context, leave.status)
      //                         .withOpacity(0.1), // withValues(alpha: 0.2),
      //                     borderRadius: BorderRadius.circular(8),
      //                     border: Border.all(
      //                       color: _getStatusColor(context, leave.status),
      //                       width: 1,
      //                     ),
      //                   ),
      //                   child: Text(
      //                     leave.status,
      //                     style: Theme.of(context)
      //                         .textTheme
      //                         .bodySmall
      //                         ?.copyWith(
      //                           color: _getStatusColor(context, leave.status),
      //                           fontWeight: FontWeight.bold,
      //                         ),
      //                   ),
      //                 ),
      //               ],
      //             ),
      //             const SizedBox(height: 8),
      //             Text(
      //               'From: ${leave.fromDate.toString().split(' ')[0]} To: ${leave.toDate.toString().split(' ')[0]}',
      //               style: Theme.of(context).textTheme.bodyMedium,
      //             ),
      //             if (leave.reason.isNotEmpty) ...[
      //               const SizedBox(height: 4),
      //               Text(
      //                 'Reason: ${leave.reason}',
      //                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
      //                       color:
      //                           Theme.of(context).colorScheme.onSurfaceVariant,
      //                     ),
      //                 maxLines: 2,
      //                 overflow: TextOverflow.ellipsis,
      //               ),
      //             ],
      //           ],
      //         ),
      //       ),
      //     ),
      //   );
      // },
      itemBuilder: (context, index) {
        final leave = controller.leaves[index];

        final leaveTypeName = leave.leaveTypeName ?? 'Unknown Leave';

        return Card(
          elevation: 0,
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withOpacity(0.3),
          margin: const EdgeInsets.only(bottom: 16.0),
          child: InkWell(
            onTap: () =>
                _showLeaveDetailsDialog(context, leave, controller),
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
                          leaveTypeName,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                                  context, leave.status)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _getStatusColor(
                                context, leave.status),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          leave.status,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: _getStatusColor(
                                    context, leave.status),
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'From: ${leave.fromDate.toString().split(' ')[0]} '
                    'To: ${leave.toDate.toString().split(' ')[0]}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  if (leave.reason.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Reason: ${leave.reason}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },   
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Theme.of(context).colorScheme.tertiary;
      case 'rejected':
        return Theme.of(context).colorScheme.error;
      case 'submitted':
        return Theme.of(context).colorScheme.secondary;
      case 'cancelled':
        return Theme.of(context)
            .colorScheme
            .error
            .withOpacity(0.7); // withValues(alpha: 0.7);
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  Future<void> _showLeaveRequestDialog(BuildContext context) async {
    final controller = context.read<LeaveController>();
    final ValueNotifier<DateTime?> startDateNotifier =
        ValueNotifier<DateTime?>(null);
    final ValueNotifier<DateTime?> endDateNotifier =
        ValueNotifier<DateTime?>(null);
    final ValueNotifier<DateTime?> halfDayDateNotifier =
        ValueNotifier<DateTime?>(null);
    final ValueNotifier<bool> isHalfDayNotifier = ValueNotifier<bool>(false);
    final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
    String? selectedLeaveType;

    LeaveType? selectedLeaveTypeObject;
    String reason = '';
    String? attachmentPath;

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: const Text('Request Leave'),
                  centerTitle: true,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Leave Type Dropdown
                        SizedBox(
                          width: double.infinity,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Leave Type',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8), // Adjust padding
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 14, // Slightly smaller font size
                                ),
                            dropdownColor:
                                Theme.of(context).colorScheme.surface,
                            items: controller.leaveTypes.map((type) {
                              return DropdownMenuItem(
                                value: type.id.toString(),
                                child: Text(
                                  type.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14, // Consistent font size
                                  ),
                                ),
                              );
                            }).toList(),
                            //onChanged: (value) => selectedLeaveType = value,
                            onChanged: (value) {
                              selectedLeaveType = value;

                              selectedLeaveTypeObject = controller.leaveTypes.firstWhere(
                                (type) => type.id.toString() == value,
                              );

                              // Reset dates when leave type changes
                              startDateNotifier.value = null;
                              endDateNotifier.value = null;
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Date Range Selection
                        ValueListenableBuilder<DateTime?>(
                          valueListenable: startDateNotifier,
                          builder: (context, startDate, _) => TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'From Date',
                              border: OutlineInputBorder(),
                            ),
                            readOnly: true,
                            controller: TextEditingController(
                              text: startDate?.toString().split(' ')[0] ?? '',
                            ),
                            onTap: () async {
                              // final date = await showDatePicker(
                              //   context: context,
                              //   initialDate: DateTime.now(),
                              //   firstDate: DateTime.now(),
                                
                              //   lastDate: DateTime.now()
                              //       .add(const Duration(days: 365)),
                              // );
                                final bool allowBackDate =
                                    selectedLeaveTypeObject!.backDateEntry == "yes";

                                final DateTime today = DateTime.now();
                                final DateTime firstDayOfCurrentYear = DateTime(today.year, 1, 1);

                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: startDateNotifier.value ?? today,
                                  firstDate: allowBackDate
                                      ? firstDayOfCurrentYear
                                      : today,
                                  lastDate: today.add(const Duration(days: 365)),
                                );

                              if (date != null) {
                                startDateNotifier.value = date;
                                if (endDateNotifier.value != null &&
                                    endDateNotifier.value!.isBefore(date)) {
                                  endDateNotifier.value = date;
                                }
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        ValueListenableBuilder<DateTime?>(
                          valueListenable: endDateNotifier,
                          builder: (context, endDate, _) => TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'To Date',
                              border: OutlineInputBorder(),
                            ),
                            readOnly: true,
                            controller: TextEditingController(
                              text: endDate?.toString().split(' ')[0] ?? '',
                            ),
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate:
                                    startDateNotifier.value ?? DateTime.now(),
                                firstDate:
                                    startDateNotifier.value ?? DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                              );
                              if (date != null) {
                                endDateNotifier.value = date;
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ✅ Wrap the whole Half Day Option with API check
                        if (controller.canTakeHalfLeave == true)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Half Day Option",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              ValueListenableBuilder<bool>(
                                valueListenable: isHalfDayNotifier,
                                builder: (context, isHalfDay, _) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: isHalfDay,
                                          onChanged: (value) {
                                            isHalfDayNotifier.value =
                                                value ?? false;
                                            if (!value!) {
                                              halfDayDateNotifier.value = null;
                                            }
                                          },
                                        ),
                                        const Text('Half Day'),
                                      ],
                                    ),
                                    if (isHalfDay) ...[
                                      const SizedBox(height: 8),
                                      ValueListenableBuilder<DateTime?>(
                                        valueListenable: halfDayDateNotifier,
                                        builder: (context, halfDayDate, _) =>
                                            TextFormField(
                                          decoration: const InputDecoration(
                                            labelText: 'Half Day Date',
                                            border: OutlineInputBorder(),
                                          ),
                                          readOnly: true,
                                          controller: TextEditingController(
                                            text: halfDayDate
                                                    ?.toString()
                                                    .split(' ')[0] ??
                                                '',
                                          ),
                                          onTap: () async {
                                            if (startDateNotifier.value !=
                                                    null &&
                                                endDateNotifier.value != null) {
                                              final date = await showDatePicker(
                                                context: context,
                                                initialDate:
                                                    startDateNotifier.value!,
                                                firstDate:
                                                    startDateNotifier.value!,
                                                lastDate:
                                                    endDateNotifier.value!,
                                              );
                                              if (date != null) {
                                                halfDayDateNotifier.value =
                                                    date;
                                              }
                                            } else {
                                              showCustomSnackBar(
                                                context,
                                                'Please select From Date and To Date first',
                                                false,
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),

                        const SizedBox(height: 16),

                        // Reason
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Reason',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                          onChanged: (value) => reason = value,
                        ),
                        const SizedBox(height: 16),

                        // Attachment
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result =
                                await FilePicker.platform.pickFiles();
                            if (result != null) {
                              attachmentPath = result.files.single.path;
                              showCustomSnackBar(
                                context,
                                'File selected: ${result.files.single.name}',
                                true,
                              );
                            }
                          },
                          icon: const Icon(Icons.attach_file),
                          label: const Text('Add Attachment'),
                        ),
                        const SizedBox(height: 24),

                        // Submit Button
                        ValueListenableBuilder<bool>(
                          valueListenable: isLoadingNotifier,
                          builder: (context, isLoading, _) => FilledButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (selectedLeaveType != null &&
                                        startDateNotifier.value != null &&
                                        endDateNotifier.value != null &&
                                        reason.isNotEmpty) {
                                      isLoadingNotifier.value = true;
                                      try {
                                        final result =
                                            await controller.requestLeave(
                                          leaveTypeId: selectedLeaveType!,
                                          startDate: startDateNotifier.value!,
                                          endDate: endDateNotifier.value!,
                                          isHalfDay: isHalfDayNotifier.value
                                              ? 'yes'
                                              : 'no',
                                          halfDayDate:
                                              halfDayDateNotifier.value,
                                          reason: reason,
                                          attachmentPath: attachmentPath,
                                        );

                                        if (result.success) {
                                          Navigator.pop(context);
                                          showCustomSnackBar(
                                              context, result.message, true);
                                        } else {
                                          showCustomSnackBar(
                                              context, result.message, false);
                                        }
                                      } finally {
                                        isLoadingNotifier.value = false;
                                      }
                                    } else {
                                      showCustomSnackBar(
                                        context,
                                        'Please fill all required fields',
                                        false,
                                      );
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Text('Submit'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showLeaveDetailsDialog(
      BuildContext context, Leave leave, LeaveController controller) async {

      // final matchingLeaveTypes = controller.leaveTypes
      // .where((type) => type.id == leave.leaveTypeId)
      // .toList();

      // final leaveTypeName = matchingLeaveTypes.isNotEmpty
      // ? matchingLeaveTypes.first.name
      // : 'Unknown Leave';
      final leaveTypeName = leave.leaveTypeName ?? 'Unknown Leave';

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: BoxConstraints(
            maxWidth: 600,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: const Text('Leave Details'),
                centerTitle: true,
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   'Leave Type: ${controller.leaveTypes.firstWhere((type) => type.id == leave.leaveTypeId).name}',
                      //   style: Theme.of(context).textTheme.titleMedium,
                      // ),
                      Text(
                        'Leave Type: $leaveTypeName',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'From: ${leave.fromDate.toString().split(' ')[0]} To: ${leave.toDate.toString().split(' ')[0]}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Status: ${leave.status}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      if (leave.reason.isNotEmpty) ...[
                        Text(
                          'Reason: ${leave.reason}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (leave.status.toLowerCase() == 'approved' ||
                          leave.status.toLowerCase() ==
                              'extension approved') ...[
                        FilledButton(
                          onPressed: () => _showWithdrawLeaveDialog(
                              context, leave, controller),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: const Text('Withdraw Leave'),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (leave.status.toLowerCase() == 'approved') ...[
                        FilledButton(
                          onPressed: () => _showExtendLeaveDialog(
                              context, leave, controller),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: const Text('Extend Leave'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showWithdrawLeaveDialog(
    BuildContext context,
    Leave leave,
    LeaveController controller,
  ) async {
    final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
    final ValueNotifier<DateTime?> fromDateNotifier =
        ValueNotifier<DateTime?>(null);
    final ValueNotifier<DateTime?> toDateNotifier =
        ValueNotifier<DateTime?>(null);
    String description = '';
    String? attachmentPath;

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: const Text('Withdraw Leave'),
                  centerTitle: true,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<DateTime?>(
                          valueListenable: fromDateNotifier,
                          builder: (context, fromDate, _) => TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'From Date',
                              border: OutlineInputBorder(),
                            ),
                            readOnly: true,
                            enabled: false,
                            controller: TextEditingController(
                              text: leave.fromDate.toString().split(' ')[0],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ValueListenableBuilder<DateTime?>(
                          valueListenable: toDateNotifier,
                          builder: (context, toDate, _) => TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'To Date',
                              border: OutlineInputBorder(),
                            ),
                            readOnly: true,
                            enabled: false,
                            controller: TextEditingController(
                              text: leave.toDate.toString().split(' ')[0],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                          onChanged: (value) => description = value,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result =
                                await FilePicker.platform.pickFiles();
                            if (result != null) {
                              attachmentPath = result.files.single.path;
                              showCustomSnackBar(
                                context,
                                'File selected: ${result.files.single.name}',
                                true,
                              );
                            }
                          },
                          icon: const Icon(Icons.attach_file),
                          label: const Text('Add Document'),
                        ),
                        const SizedBox(height: 24),
                        ValueListenableBuilder<bool>(
                          valueListenable: isLoadingNotifier,
                          builder: (context, isLoading, _) => FilledButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (description.isNotEmpty) {
                                      isLoadingNotifier.value = true;
                                      try {
                                        final result =
                                            await controller.withdrawLeave(
                                          appId: leave.id.toString(),
                                          fromDate: leave.fromDate,
                                          toDate: leave.toDate,
                                          description: description,
                                          attachmentPath: attachmentPath,
                                        );

                                        if (result.success) {
                                          Navigator.pop(
                                              context); // Close withdraw dialog
                                          Navigator.pop(
                                              context); // Close details dialog
                                          showCustomSnackBar(
                                              context, result.message, true);
                                        } else {
                                          showCustomSnackBar(
                                              context, result.message, false);
                                        }
                                      } finally {
                                        isLoadingNotifier.value = false;
                                      }
                                    } else {
                                      showCustomSnackBar(
                                        context,
                                        'Please fill all required fields',
                                        false,
                                      );
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Text('Submit'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showExtendLeaveDialog(
    BuildContext context,
    Leave leave,
    LeaveController controller,
  ) async {
    final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
    final ValueNotifier<DateTime?> fromDateNotifier =
        ValueNotifier<DateTime?>(null);
    final ValueNotifier<DateTime?> toDateNotifier =
        ValueNotifier<DateTime?>(null);
    String description = '';
    String? attachmentPath;

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: const Text('Extend Leave'),
                  centerTitle: true,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<DateTime?>(
                          valueListenable: fromDateNotifier,
                          builder: (context, fromDate, _) => TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'From Date',
                              border: OutlineInputBorder(),
                            ),
                            readOnly: true,
                            controller: TextEditingController(
                              text: fromDate?.toString().split(' ')[0] ?? '',
                            ),
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate:
                                    leave.toDate.add(const Duration(days: 1)),
                                firstDate:
                                    leave.toDate.add(const Duration(days: 1)),
                                lastDate:
                                    leave.toDate.add(const Duration(days: 365)),
                              );
                              if (date != null) {
                                fromDateNotifier.value = date;
                                if (toDateNotifier.value != null &&
                                    toDateNotifier.value!.isBefore(date)) {
                                  toDateNotifier.value = date;
                                }
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        ValueListenableBuilder<DateTime?>(
                          valueListenable: toDateNotifier,
                          builder: (context, toDate, _) => TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'To Date',
                              border: OutlineInputBorder(),
                            ),
                            readOnly: true,
                            controller: TextEditingController(
                              text: toDate?.toString().split(' ')[0] ?? '',
                            ),
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: fromDateNotifier.value ??
                                    leave.toDate.add(const Duration(days: 1)),
                                firstDate: fromDateNotifier.value ??
                                    leave.toDate.add(const Duration(days: 1)),
                                lastDate:
                                    leave.toDate.add(const Duration(days: 365)),
                              );
                              if (date != null) {
                                toDateNotifier.value = date;
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                          onChanged: (value) => description = value,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result =
                                await FilePicker.platform.pickFiles();
                            if (result != null) {
                              attachmentPath = result.files.single.path;
                              showCustomSnackBar(
                                context,
                                'File selected: ${result.files.single.name}',
                                true,
                              );
                            }
                          },
                          icon: const Icon(Icons.attach_file),
                          label: const Text('Add Document'),
                        ),
                        const SizedBox(height: 24),
                        ValueListenableBuilder<bool>(
                          valueListenable: isLoadingNotifier,
                          builder: (context, isLoading, _) => FilledButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (fromDateNotifier.value != null &&
                                        toDateNotifier.value != null &&
                                        description.isNotEmpty) {
                                      isLoadingNotifier.value = true;
                                      try {
                                        final result =
                                            await controller.extendLeave(
                                          appId: leave.id.toString(),
                                          fromDate: fromDateNotifier.value!,
                                          toDate: toDateNotifier.value!,
                                          description: description,
                                          attachmentPath: attachmentPath,
                                        );

                                        if (result.success) {
                                          Navigator.pop(
                                              context); // Close extend dialog
                                          Navigator.pop(
                                              context); // Close details dialog
                                          showCustomSnackBar(
                                              context, result.message, true);
                                        } else {
                                          showCustomSnackBar(
                                              context, result.message, false);
                                        }
                                      } finally {
                                        isLoadingNotifier.value = false;
                                      }
                                    } else {
                                      showCustomSnackBar(
                                        context,
                                        'Please fill all required fields',
                                        false,
                                      );
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Text('Submit'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
