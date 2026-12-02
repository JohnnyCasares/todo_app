import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app/2_application/core/navigation/destinations.dart';
import 'package:todo_app/2_application/pages/create_todo_collection/create_todo_collection_page.dart';
import 'package:todo_app/2_application/pages/overview/bloc/cubit/todo_overview_cubit.dart';
import 'package:todo_app/2_application/pages/settings/settings_page.dart';

///DisappearingBottomNavigationBar is used for mobile and smal vertical content
class DisappearingBottomNavigationBar extends StatelessWidget {
  const DisappearingBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      elevation: 0,
      backgroundColor: Colors.white,
      destinations: destinations.map<NavigationDestination>((d) {
        return NavigationDestination(icon: Icon(d.icon), label: d.routeName);
      }).toList(),
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
    );
  }
}

/// DisappearingNavigationRail is used when the app is in a big display or horizontal...
class DisappearingNavigationRail extends StatelessWidget {
  const DisappearingNavigationRail({
    super.key,
    required this.backgroundColor,
    required this.selectedIndex,
    this.onDestinationSelected,
  });

  final Color backgroundColor;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      backgroundColor: backgroundColor,
      onDestinationSelected: onDestinationSelected,
      groupAlignment: -0.85,
      destinations: destinations.map<NavigationRailDestination>((d) {
        return NavigationRailDestination(
          icon: Icon(d.icon),
          label: Text(d.routeName),
        );
      }).toList(),
      leading: IconButton(
        key: Key('create-todo-collection'),
        onPressed: () async {
          final created = await context.pushNamed<bool>(
            CreateToDoCollectionPage.pageConfig.routeName,
          );
          if (created == true && context.mounted) {
            context.read<ToDoOverviewCubit>().readToDoCollections();
          }
        },
        icon: Icon(CreateToDoCollectionPage.pageConfig.icon),
        tooltip: 'Add collection',
      ),
      trailingAtBottom: true,
      trailing: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: IconButton(
          onPressed: () => context.goNamed(SettingsPage.pageConfig.routeName),
          icon: Icon(SettingsPage.pageConfig.icon),
        ),
      ),
    );
  }
}
