import 'package:flutter/material.dart';
import 'package:gmda_hr/ui/ui.dart';

class SomeThingErrorWidget extends StatefulWidget {
  const SomeThingErrorWidget({Key? key}) : super(key: key);

  @override
  State<SomeThingErrorWidget> createState() => _SomeThingErrorWidgetState();
}

class _SomeThingErrorWidgetState extends State<SomeThingErrorWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showCustomSnackBar(context, "Something Went Wrong!", false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: const Center(
        child: Text('Something went wrong'),
      ),
      // bottomNavigationBar: const BottomNavigationBarWidget(currentIndex: 0),
    );
  }
}
