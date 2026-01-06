import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomAppBar extends StatefulWidget {
  const CustomAppBar({super.key});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  final serverConnectionStatus = true;
  late Timer timeTimer, dateTimer;
  String nowTime = DateFormat('HH:mm').format(DateTime.now()).toString();
  String nowDate = DateFormat.MEd('ja').format(DateTime.now()).toString();

  Text _getServerConnectionStatusText() {
    if (serverConnectionStatus) {
      return Text(
        "接続：良",
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
            color: const Color.fromARGB(255, 59, 172, 49),
            fontWeight: FontWeight.bold),
      );
    } else {
      return Text(
        "接続：不良",
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
            color: const Color.fromRGBO(216, 83, 66, 1.0),
            fontWeight: FontWeight.bold),
      );
    }
  }

  void _onTimeTimer(Timer timer) {
    var newTime = DateFormat('HH:mm').format(DateTime.now());
    setState(() {
      nowTime = newTime;
    });
  }

  void _onDateTimer(Timer timer) {
    var newDate = DateFormat.MEd('ja').format(DateTime.now()).toString();
    setState(() {
      nowDate = newDate;
    });
  }

  @override
  void initState() {
    super.initState();
    timeTimer = Timer.periodic(const Duration(seconds: 1), _onTimeTimer);
    dateTimer = Timer.periodic(const Duration(hours: 1), _onDateTimer);
  }

  @override
  void dispose() {
    super.dispose();
    timeTimer.cancel();
    dateTimer.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10, bottom: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(
          nowDate,
          style: Theme.of(context)
              .textTheme
              .titleLarge!
              .copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(
          width: 8,
        ),
        Text(
          nowTime,
          style: Theme.of(context)
              .textTheme
              .titleLarge!
              .copyWith(fontWeight: FontWeight.bold),
        ),
        Expanded(child: _getServerConnectionStatusText()),
        const SizedBox(
          width: 16,
        ),
        // Logo
        Container(
            margin: const EdgeInsets.only(left: 12),
            width: 50,
            height: 60,
            child: Image.asset(
              'assets/XTC_Logo.png',
              fit: BoxFit.fitWidth,
            )),
      ]),
    );
  }
}
