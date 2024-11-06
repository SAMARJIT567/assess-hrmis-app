import 'package:flutter/material.dart';
import 'package:gmda_hr/ui/ui.dart';

class NetworkErrorWidget extends StatefulWidget {
  const NetworkErrorWidget({Key? key}) : super(key: key);

  @override
  State<NetworkErrorWidget> createState() => _NetworkErrorWidgetState();
}

class _NetworkErrorWidgetState extends State<NetworkErrorWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showCustomSnackBar(context, "No Internet", false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: const Center(
          child: Text('No internet'),
        ),
        // bottomNavigationBar: const BottomNavigationBarWidget(currentIndex: 0),
      ),
    );
  }
}
