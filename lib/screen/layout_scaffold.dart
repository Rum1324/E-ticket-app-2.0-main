import 'package:xtc_e_ticket_client/provider/active_page_provider.dart';
import 'package:xtc_e_ticket_client/screen/ticket_validation_screen.dart';
import 'package:xtc_e_ticket_client/widget/custom_app_bar.dart';
import 'package:xtc_e_ticket_client/screen/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LayoutScaffold extends ConsumerStatefulWidget {
  const LayoutScaffold({super.key});

  @override
  ConsumerState<LayoutScaffold> createState() => _TabsScreenState();
}

class _TabsScreenState extends ConsumerState<LayoutScaffold> {
  bool isError = false;
  String mainAppErrorMessage = '';

  void setIsError(bool error) {
    setState(() {
      isError = error;
    });
  }

  void setMainAppErrorMessage(String msg) {
    setState(() {
      mainAppErrorMessage = msg;
    });
  }

  void _selectPage(int index) {
    ref.read(activePageIndexProvider.notifier).setActivePageIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final activePageIndex = ref.watch(activePageIndexProvider);

    Widget activePage = TicketValidationScreen(
        setIsError: setIsError, setMainAppErrorMessage: setMainAppErrorMessage);

    if (activePageIndex == 1) {
      activePage = const SettingsScreen();
    }

    if (isError) {
      activePage = SizedBox(
        height: 500,
        child: Center(
          child: Text(
            mainAppErrorMessage,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Scaffold(
          backgroundColor: Theme.of(context).colorScheme.onTertiary,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
            child: Column(
              children: [
                const CustomAppBar(),
                Expanded(child: activePage),
              ],
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: const Color.fromRGBO(205, 213, 255, 1),
            iconSize: 40,
            selectedFontSize: 20,
            unselectedFontSize: 18,
            onTap: _selectPage,
            currentIndex: activePageIndex,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: "認証"),
              BottomNavigationBarItem(icon: Icon(Icons.settings), label: "設定"),
            ],
          ),
        ),
      ),
    );
  }
}

