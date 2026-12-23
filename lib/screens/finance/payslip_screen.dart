import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:gmda_hr/controllers/controllers.dart';
import 'package:gmda_hr/common/common.dart';

class PayslipScreen extends StatelessWidget {
  const PayslipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PayslipController(),
      child: const _PayslipScreenContent(),
    );
  }
}

class _PayslipScreenContent extends StatefulWidget {
  const _PayslipScreenContent();

  @override
  State<_PayslipScreenContent> createState() =>
      _PayslipScreenContentState();
}

class _PayslipScreenContentState extends State<_PayslipScreenContent> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final controller = context.watch<PayslipController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payslip'),
        centerTitle: true,
        backgroundColor:
            Theme.of(context).colorScheme.primaryContainer,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ============================================================
            // MONTH & YEAR SELECTION
            // ============================================================

            const Text(
              'Select Month & Year',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                // MONTH
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: selectedMonth,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(
                        Icons.calendar_month,
                        size: 22,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    items: List.generate(12, (index) {
                      final month = index + 1;

                      return DropdownMenuItem<int>(
                        value: month,
                        child: Text(
                          Helper.getMonthName(index),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedMonth = value;
                        });
                      }
                    },
                  ),
                ),

                const SizedBox(width: 12),

                // YEAR
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: selectedYear,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(
                        Icons.date_range,
                        size: 22,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    items: List.generate(10, (index) {
                      final year = today.year - 5 + index;

                      return DropdownMenuItem<int>(
                        value: year,
                        child: Text(
                          year.toString(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedYear = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ============================================================
            // VIEW PAYSLIP BUTTON
            // ============================================================

            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed:
                    controller.apiStatus == ApiCallStatus.loading
                        ? null
                        : () async {
                            debugPrint(
                              'Selected Month: $selectedMonth, '
                              'Year: $selectedYear',
                            );

                            await controller.fetchPayslip(
                              selectedMonth,
                              selectedYear,
                            );
                          },
                icon:
                    controller.apiStatus == ApiCallStatus.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.receipt_long),
                label: Text(
                  controller.apiStatus == ApiCallStatus.loading
                      ? 'Loading...'
                      : 'View Payslip',
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ============================================================
            // STATUS MESSAGES
            // ============================================================

            if (controller.apiStatus == ApiCallStatus.empty)
              _buildMessageCard(
                context,
                'Salary slip is not available for the selected month.',
                Icons.info_outline,
              ),

            if (controller.apiStatus == ApiCallStatus.error)
              _buildMessageCard(
                context,
                'Unable to load payslip. Please try again.',
                Icons.error_outline,
              ),

            if (controller.apiStatus == ApiCallStatus.networkError)
              _buildMessageCard(
                context,
                'Network error. Please check your internet connection.',
                Icons.wifi_off,
              ),

            // ============================================================
            // PAYSLIP
            // ============================================================

            if (controller.apiStatus == ApiCallStatus.success &&
                controller.salary != null)
              _buildPayslip(
                context,
                controller,
              ),
          ],
        ),
      ),
    );
  }

  // ====================================================================
  // MESSAGE CARD
  // ====================================================================

  Widget _buildMessageCard(
    BuildContext context,
    String message,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Icon(
                icon,
                size: 42,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ====================================================================
  // MAIN PAYSLIP
  // ====================================================================

  Widget _buildPayslip(
    BuildContext context,
    PayslipController controller,
  ) {
    final salary = controller.salary!;
    final salaryBlock = controller.salaryBlock;
    final empDetails = controller.empDetails;

    final employee = empDetails?['employee'];

    final String employeeCode =
        empDetails?['emp_code']?.toString() ??
            salary['emp_code']?.toString() ??
            '';

    final String employeeName =
        empDetails?['name']?.toString() ??
            salary['emp_name']?.toString() ??
            '';

    // final String designation =
    //     employee?['designation']?.toString() ??
    //         salary['designation']?.toString() ??
    //         '';

    // final String department =
    //     salary['department']?.toString() ??
    //         employee?['department']?.toString() ??
    //         '';
    final String designation =
    salary['designation']?.toString() ?? '-';

    final String department =
    salary['department']?.toString() ?? '-';  

    final String accountNo =
        salary['account_no']?.toString() ??
            employee?['bank_ac_no']?.toString() ??
            '';

    final String ifsc =
        salary['ifsc_code']?.toString() ??
            employee?['bank_ifsc_no']?.toString() ??
            '';

    final String pan =
        employee?['pan_no']?.toString() ??
            '';

    final int month =
        _toInt(salaryBlock?['month']) ??
            _toInt(salary['month']) ??
            selectedMonth;

    final int year =
        _toInt(salaryBlock?['year']) ??
            _toInt(salary['year']) ??
            selectedYear;

    final String financialYear =
        salary['financial_year']?.toString() ??
            _financialYear(month, year);

    // ---------------------------------------------------------------
    // Calculate payslip totals according to the actual payslip logic.
    //
    // Basic Pay = Pay Band Pay + Grade Pay.
    // Therefore BASICPAY is displayed but NOT added again.
    //
    // HBA EMI = HBA Principal + HBA Interest.
    // Therefore HBAEMI is displayed but NOT added again.
    // ---------------------------------------------------------------

    final claims = controller.claims;

    final deductions = controller.deductions;

    double totalEarnings = 0;

    for (final claim in claims) {
      final item = Map<String, dynamic>.from(claim);

      final code =
          item['salary_head_code']?.toString().toUpperCase() ?? '';

      // Basic Pay is Pay Band Pay + Grade Pay.
      // Do not add BASICPAY again.
      if (code == 'BASICPAY') {
        continue;
      }

      // GROSS is a calculated/summary field.
      if (code == 'GROSS') {
        continue;
      }

      totalEarnings += _toDouble(item['amount']);
    }

    double totalDeductions = 0;

    // for (final deduction in deductions) {
    //   final item = Map<String, dynamic>.from(deduction);

    //   final code =
    //       item['salary_head_code']?.toString().toUpperCase() ?? '';

    //   // HBA EMI is already represented by:
    //   // HBA Principal + HBA Interest.
    //   if (code == 'HBAEMI') {
    //     continue;
    //   }

    //   if (code == 'DEDUC') {
    //     continue;
    //   }

    //   totalDeductions += _toDouble(item['amount']);
    // }

    for (final item in deductions) {
      final code = '${item['salary_head_code'] ?? ''}'.toUpperCase();

  // Principal and Interest are already included in HBA EMI
      if (code == 'HBAPIN' || code == 'HBAINT') {
        continue;
      }

        totalDeductions +=
            double.tryParse('${item['amount'] ?? 0}') ?? 0;
      }

// Round total deduction to 0 decimal places
      totalDeductions = totalDeductions.roundToDouble();

    final double netPay =
        totalEarnings - totalDeductions;

    final netPayInWords = _amountInWords(netPay);     

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ==========================================================
            // HEADER
            // ==========================================================

            _buildHeader(context),

            const SizedBox(height: 18),

            const Divider(
              thickness: 1.5,
            ),

            const SizedBox(height: 12),

            // ==========================================================
            // PAYSLIP MONTH
            // ==========================================================

            Text(
              'PAY SLIP FOR ${_monthName(month).toUpperCase()}, $year',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              'Financial Year: $financialYear',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 16),

            // ==========================================================
            // EMPLOYEE DETAILS
            // ==========================================================

            _buildEmployeeDetails(
              employeeCode: employeeCode,
              employeeName: employeeName,
              designation: designation,
              department: department,
              accountNo: accountNo,
              ifsc: ifsc,
              pan: pan,
            ),

            const SizedBox(height: 18),

            // ==========================================================
            // CLAIMS
            // ==========================================================

            _buildSectionTitle(
              context,
              'Claims',
            ),

            const SizedBox(height: 6),

            ...claims.map((claim) {
              final item =
                  Map<String, dynamic>.from(claim);

              return _buildSalaryItem(
                item,
                isDeduction: false,
              );
            }),

            const SizedBox(height: 8),

            _buildTotalRow(
              'Total Earnings',
              totalEarnings,
            ),

            const SizedBox(height: 18),

            // ==========================================================
            // DEDUCTIONS
            // ==========================================================

            _buildSectionTitle(
              context,
              'Deductions',
            ),

            const SizedBox(height: 6),

            ...deductions.map((deduction) {
              final item =
                  Map<String, dynamic>.from(deduction);

              return _buildSalaryItem(
                item,
                isDeduction: true,
              );
            }),

            const SizedBox(height: 8),

            _buildTotalRow(
              'Total Deductions',
              totalDeductions,
            ),

            const SizedBox(height: 4),

            // ==========================================================
            // NET PAY
            // ==========================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 4,
              ),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.shade800,
                    width: 1.5,
                  ),
                  bottom: BorderSide(
                    color: Colors.grey.shade800,
                    width: 1.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'NET PAY',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    _currency(netPay),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ==========================================================
            // AMOUNT IN WORDS
            // ==========================================================

            // const Text(
            //   'Amount in words:',
            //   style: TextStyle(
            //     fontSize: 13,
            //     fontWeight: FontWeight.w500,
            //   ),
            // ),
            Text(
              'Amount in words: ${_amountInWords(netPay)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),            

            const SizedBox(height: 20),

            // ==========================================================
            // FOOTER
            // ==========================================================

            Center(
              child: Text(
                '— This is a computer generated payslip '
                'and does not require a signature —',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // ====================================================================
  // HEADER
  // ====================================================================

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        // --------------------------------------------------------------
        // LOGO
        //
        // If you have the Board logo in assets, replace this Container
        // with Image.asset(...)
        // --------------------------------------------------------------

        // Container(
        //   width: 70,
        //   height: 70,
        //   decoration: BoxDecoration(
        //     shape: BoxShape.circle,
        //     border: Border.all(
        //       color: Colors.grey.shade400,
        //     ),
        //   ),
        //   child: const Icon(
        //     Icons.account_balance,
        //     size: 40,
        //   ),
        // ),

        // Container(
        //   width: 90,
        //   height: 90,
        //   decoration: BoxDecoration(
        //     shape: BoxShape.circle,
        //     border: Border.all(
        //       color: Colors.grey.shade300,
        //     ),
        //   ),
        //   padding: const EdgeInsets.all(8),
        //   child: ClipOval(
        //     child: Image.network(
        //       'https://assebhrms.in/finance/public/logo/logonew.png',
        //       fit: BoxFit.contain,
        //       errorBuilder: (context, error, stackTrace) {
        //         return const Icon(
        //           Icons.account_balance,
        //           size: 40,
        //         );
        //       },
        //       loadingBuilder: (context, child, loadingProgress) {
        //         if (loadingProgress == null) {
        //           return child;
        //         }

        //         return const Center(
        //           child: SizedBox(
        //             width: 25,
        //             height: 25,
        //             child: CircularProgressIndicator(
        //               strokeWidth: 2,
        //             ),
        //           ),
        //         );
        //       },
        //     ),
        //   ),
        // ),        

        Image.asset(
          'assets/logo.png',
          height: 100,
        ),
        const SizedBox(height: 10),

        const Text(
          'Assam State School Education Board, Division II',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          'Bamunimaidam, Guwahati-781021',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  // ====================================================================
  // EMPLOYEE DETAILS
  // ====================================================================

  Widget _buildEmployeeDetails({
    required String employeeCode,
    required String employeeName,
    required String designation,
    required String department,
    required String accountNo,
    required String ifsc,
    required String pan,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(
          color: Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [

          // _buildEmployeeDetailRow(
          //   'Emp Code',
          //   employeeCode,
          // ),

          _buildEmployeeDetailRow(
            'Name',
            employeeName,
          ),

          _buildEmployeeDetailRow(
            'Designation',
            designation,
          ),

          // _buildEmployeeDetailRow(
          //   'Department',
          //   department,
          // ),

          // _buildEmployeeDetailRow(
          //   'Bank A/C No.',
          //   accountNo,
          // ),

          // _buildEmployeeDetailRow(
          //   'IFSC Code',
          //   ifsc,
          // ),

          // _buildEmployeeDetailRow(
          //   'PAN',
          //   pan,
          //   showDivider: false,
          // ),
        ],
      ),
    );
  }

  Widget _buildEmployeeDetailRow(
    String label,
    String value, {
    bool showDivider = true,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 7,
      ),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  // SECTION TITLE
  // ====================================================================

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(
        bottom: 7,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context)
                .colorScheme
                .primary,
            width: 1,
          ),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Theme.of(context)
              .colorScheme
              .primary,
        ),
      ),
    );
  }

  // ====================================================================
  // SALARY ITEM
  // ====================================================================

  // Widget _buildSalaryItem(
  //   Map<String, dynamic> item, {
  //   required bool isDeduction,
  // }) {
  //   final String code =
  //       item['salary_head_code']
  //               ?.toString()
  //               .toUpperCase() ??
  //           '';

  //   final String name =
  //       item['salary_head_name']?.toString() ??
  //           item['pay_name']?.toString() ??
  //           item['name']?.toString() ??
  //           (isDeduction ? 'Deduction' : 'Income');

  //   final double amount =
  //       _toDouble(item['amount']);

  //   // ---------------------------------------------------------------
  //   // Basic Pay is displayed as an informational row.
  //   // ---------------------------------------------------------------

  //   final bool isBasicPay = code == 'BASICPAY';

  //   final bool isHbaEmi = code == 'HBAEMI';

  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.symmetric(
  //       vertical: 7,
  //     ),
  //     decoration: BoxDecoration(
  //       border: Border(
  //         bottom: BorderSide(
  //           color: Colors.grey.shade200,
  //         ),
  //       ),
  //     ),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [

  //         Expanded(
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Expanded(
  //                 child: Text(
  //                   name,
  //                   style: TextStyle(
  //                     fontSize: 12,
  //                     fontWeight: isBasicPay || isHbaEmi
  //                         ? FontWeight.w500
  //                         : FontWeight.normal,
  //                   ),
  //                 ),
  //               ),

  //               // Small indicator for informational rows
  //               if (isBasicPay)
  //                 const Padding(
  //                   padding: EdgeInsets.only(left: 4),
  //                   child: Text(
  //                     '(included in Pay Band + Grade Pay)',
  //                     style: TextStyle(
  //                       fontSize: 9,
  //                       color: Colors.grey,
  //                     ),
  //                   ),
  //                 ),

  //               if (isHbaEmi)
  //                 const Padding(
  //                   padding: EdgeInsets.only(left: 4),
  //                   child: Text(
  //                     '(included above)',
  //                     style: TextStyle(
  //                       fontSize: 9,
  //                       color: Colors.grey,
  //                     ),
  //                   ),
  //                 ),
  //             ],
  //           ),
  //         ),

  //         const SizedBox(width: 8),

  //         Text(
  //           _currency(amount),
  //           textAlign: TextAlign.right,
  //           style: const TextStyle(
  //             fontSize: 12,
  //             fontWeight: FontWeight.w600,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

    Widget _buildSalaryItem(
      Map<String, dynamic> item, {
      required bool isDeduction,
    }) {
      final String code =
          item['salary_head_code']
                  ?.toString()
                  .toUpperCase() ??
              '';

      final String name =
          item['salary_head_name']?.toString() ??
              item['pay_name']?.toString() ??
              item['name']?.toString() ??
              (isDeduction ? 'Deduction' : 'Income');

      final double amount = _toDouble(item['amount']);

      // ---------------------------------------------------------------
      // Percentage
      // ---------------------------------------------------------------
      final String? percentage =
          item['percentage']?.toString();

      // Show percentage only for DA, HRA and NPS
      final bool showPercentage =
          (code == 'DA' ||
              code == 'HRA' ||
              code == 'NPS') &&
          percentage != null &&
          percentage.isNotEmpty &&
          percentage != 'null';

      // ---------------------------------------------------------------
      // Basic Pay is displayed as an informational row.
      // ---------------------------------------------------------------
      final bool isBasicPay = code == 'BASICPAY';

      final bool isHbaEmi = code == 'HBAEMI';

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: 7,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade200,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Flexible(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  isBasicPay || isHbaEmi
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                            ),
                          ),
                        ),

                        // ------------------------------------------------
                        // Show percentage for DA / HRA / NPS
                        // ------------------------------------------------
                      if (showPercentage)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Transform.translate(
                            offset: const Offset(0, 2),
                            child: Text(
                              '(${percentage.replaceFirst(RegExp(r'\.00$'), '')}%)',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                        // ------------------------------------------------
                        // Basic Pay information
                        // ------------------------------------------------
                        if (isBasicPay)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Transform.translate(
                              offset: const Offset(0, 2),
                              child: const Text(
                                '(included in Pay Band + Grade Pay)',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        // ------------------------------------------------
                        // HBA EMI information
                        // ------------------------------------------------
                      if (isHbaEmi)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Transform.translate(
                            offset: const Offset(0, 2),
                            child: const Text(
                              '(included Principal + Interest)',
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Text(
              _currency(amount),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

  // ====================================================================
  // TOTAL ROW
  // ====================================================================

  Widget _buildTotalRow(
    String title,
    double amount,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 9,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade700,
            width: 1,
          ),
          bottom: BorderSide(
            color: Colors.grey.shade700,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$title:',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            _currency(amount),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  // MONTH NAME
  // ====================================================================

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month < 1 || month > 12) {
      return '';
    }

    return months[month - 1];
  }

  // ====================================================================
  // FINANCIAL YEAR
  // ====================================================================

  String _financialYear(
    int month,
    int year,
  ) {
    if (month >= 4) {
      return '$year-${year + 1}';
    }

    return '${year - 1}-$year';
  }

  // ====================================================================
  // NUMBER CONVERSION
  // ====================================================================

  int? _toInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    return int.tryParse(
      value.toString(),
    );
  }

  double _toDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }

  // ====================================================================
  // CURRENCY
  // ====================================================================

  String _currency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  // ====================================================================
// AMOUNT IN WORDS
// ====================================================================

    String _amountInWords(double amount) {
      final int rupees = amount.floor();
      final int paise = ((amount - rupees) * 100).round();

      String result = '';

      if (rupees > 0) {
        result = '${_numberToWords(rupees)} Rupees';
      } else {
        result = 'Zero Rupees';
      }

      if (paise > 0) {
        result += ' and ${_numberToWords(paise)} Paise';
      }

      result += ' Only';

      return result;
    }

    String _numberToWords(int number) {
      if (number == 0) {
        return 'Zero';
      }

      const ones = [
        '',
        'One',
        'Two',
        'Three',
        'Four',
        'Five',
        'Six',
        'Seven',
        'Eight',
        'Nine',
        'Ten',
        'Eleven',
        'Twelve',
        'Thirteen',
        'Fourteen',
        'Fifteen',
        'Sixteen',
        'Seventeen',
        'Eighteen',
        'Nineteen',
      ];

      const tens = [
        '',
        '',
        'Twenty',
        'Thirty',
        'Forty',
        'Fifty',
        'Sixty',
        'Seventy',
        'Eighty',
        'Ninety',
      ];

      String convertBelowThousand(int n) {
        String result = '';

        if (n >= 100) {
          result += '${ones[n ~/ 100]} Hundred';
          n %= 100;

          if (n > 0) {
            result += ' ';
          }
        }

        if (n >= 20) {
          result += tens[n ~/ 10];

          if (n % 10 != 0) {
            result += ' ${ones[n % 10]}';
          }
        } else if (n > 0) {
          result += ones[n];
        }

        return result;
      }

      String result = '';

      // Crores
      if (number >= 10000000) {
        result +=
            '${convertBelowThousand(number ~/ 10000000)} Crore';
        number %= 10000000;

        if (number > 0) {
          result += ' ';
        }
      }

      // Lakhs
      if (number >= 100000) {
        result +=
            '${convertBelowThousand(number ~/ 100000)} Lakh';
        number %= 100000;

        if (number > 0) {
          result += ' ';
        }
      }

      // Thousands
      if (number >= 1000) {
        result +=
            '${convertBelowThousand(number ~/ 1000)} Thousand';
        number %= 1000;

        if (number > 0) {
          result += ' ';
        }
      }

      // Remaining hundreds/tens/ones
      if (number > 0) {
        result += convertBelowThousand(number);
      }

      return result.trim();
    }
}