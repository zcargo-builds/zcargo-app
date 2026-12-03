// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ZCargo';

  @override
  String get login => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get logout => 'Sign out';

  @override
  String get orders => 'Orders';

  @override
  String get orderDetails => 'Order details';

  @override
  String get tracking => 'Tracking';

  @override
  String get wallet => 'Wallet';

  @override
  String get profile => 'Profile';

  @override
  String get retry => 'Retry';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get status => 'Status';

  @override
  String get reference => 'Reference';

  @override
  String get pickup => 'Pickup';

  @override
  String get dropoff => 'Drop-off';

  @override
  String get weight => 'Weight (kg)';

  @override
  String get lastUpdate => 'Last update';

  @override
  String get driverTrips => 'My trips';

  @override
  String get dispatcherBoard => 'Dispatch board';

  @override
  String get adminDashboard => 'Dashboard';

  @override
  String get errorGeneric => 'Something went wrong, try again';

  @override
  String get sessionExpired => 'Session expired, sign in again';

  @override
  String get permissions => 'Permissions';

  @override
  String get role => 'Role';

  @override
  String get company => 'Company';

  @override
  String get notConfigured => 'Server connection is not configured';

  @override
  String get live => 'Live';

  @override
  String get noPosition => 'No position yet';
}
