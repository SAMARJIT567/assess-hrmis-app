import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gmda_hr/common/common.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CupertinoActivityIndicator(
          radius: loadingRadius,
        ),
      ),
    );
  }
}
