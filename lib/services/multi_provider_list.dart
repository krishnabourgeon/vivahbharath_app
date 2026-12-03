


import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:vivahbharath_app/provider/drawer_provider.dart';
import 'package:vivahbharath_app/provider/home_provider.dart';
import 'package:vivahbharath_app/provider/inbox_provider.dart';
import 'package:vivahbharath_app/provider/manage_account_provider.dart';
import 'package:vivahbharath_app/provider/matches_provider.dart';
import 'package:vivahbharath_app/provider/register_provider.dart';

class MultiProviderList {
  static List<SingleChildWidget> providerList = [
    ChangeNotifierProvider(create: (_) => RegisterProvider()),
    ChangeNotifierProvider(create: (_) => HomeProvider()),
    ChangeNotifierProvider(create: (_) => MatchesProvider()),
    ChangeNotifierProvider(create: (_) => InboxProvider()),
    ChangeNotifierProvider(create: (_) => DrawerProvider()),
    ChangeNotifierProvider(create: (_) => ManageAccountProvider())
  ];
}
