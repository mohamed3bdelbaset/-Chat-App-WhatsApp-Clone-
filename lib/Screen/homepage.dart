import 'package:chat_app/Controoler/navigation_controller.dart';
import 'package:chat_app/Controoler/notification_controller.dart';
import 'package:chat_app/States/navigation_states.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> items = ['updates', 'call', 'connections', 'chats', 'settings'];
  @override
  void initState() {
    super.initState();
    NotificationController.instance.setupFCMListeners(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<Navigationcontroller, Navigationstates>(
      builder: (context, state) {
        if (state is NavigationChangeState)
          return Scaffold(
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: state.currentIndex,
              type: BottomNavigationBarType.fixed,
              onTap:
                  (value) => BlocProvider.of<Navigationcontroller>(
                    context,
                  ).move(value),
              items: [for (String i in items) barItems(i, state.currentIndex)],
              unselectedItemColor: Colors.grey,
              selectedItemColor: context.defaultColor,
            ),
            body: state.selectedScreen,
          );
        else
          return SizedBox();
      },
    );
  }

  BottomNavigationBarItem barItems(String item, int index) {
    return BottomNavigationBarItem(
      icon: Image.asset(
        'assets/$item.png',
        fit: BoxFit.contain,
        height: context.IconSize,
        width: context.IconSize,
        color:
            item == items[index]
                ? context.isDark
                    ? Colors.white
                    : Colors.black
                : context.isDark
                ? Colors.grey.shade600
                : Colors.grey.shade400,
        filterQuality: FilterQuality.high,
      ),
      label: item.substring(0, 1).toUpperCase() + item.substring(1),
    );
  }
}
