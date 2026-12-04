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
  String get refreshLocation => 'Refresh location';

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

  @override
  String get cod => 'Cash on delivery';

  @override
  String get noCollections => 'No collections';

  @override
  String get expected => 'Expected';

  @override
  String get collected => 'Collected';

  @override
  String get shortfall => 'Cash shortfall';

  @override
  String get settlementPreview => 'Settlement preview';

  @override
  String get commission => 'Commission';

  @override
  String get handlingFee => 'Handling fee';

  @override
  String get netToCompany => 'Net to company';

  @override
  String get holdDays => 'Hold days';

  @override
  String get close => 'Close';

  @override
  String get collect => 'Record collection';

  @override
  String get handover => 'Hand over cash';

  @override
  String get transactions => 'Transactions';

  @override
  String get noTransactions => 'No transactions';

  @override
  String get available => 'Available';

  @override
  String get held => 'Held';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get noAccount => 'No wallet account for this user';

  @override
  String get noTrips => 'No trips';

  @override
  String get truck => 'Truck';

  @override
  String get nextAction => 'Next action';

  @override
  String get cargo => 'Cargo';

  @override
  String get price => 'Price';

  @override
  String get loginSubtitle => 'Sign in to follow your shipments and wallet';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get invalidPassword => 'Password must be at least 6 characters';

  @override
  String get secureLogin =>
      'Secure sign-in — the password is never stored on the device';

  @override
  String get greeting => 'Welcome';

  @override
  String get activeShipments => 'Active shipments';

  @override
  String get shipmentUnit => 'shipments';

  @override
  String get inTransit => 'In transit';

  @override
  String get delivered => 'Delivered';

  @override
  String get recentOrders => 'Recent orders';

  @override
  String get noOrdersHint => 'Create an order and it will show up here';

  @override
  String get orderValue => 'Order value';

  @override
  String get priceOnQuote => 'Price at quote';

  @override
  String get route => 'Route';

  @override
  String get shipmentDetails => 'Shipment details';

  @override
  String get liveTracking => 'Live tracking';

  @override
  String get distanceToNext => 'To next stop';

  @override
  String get speed => 'Speed';

  @override
  String get openStreetMap => 'OpenStreetMap';

  @override
  String get expectedToCollect => 'Expected to collect';

  @override
  String get collectionUnit => 'collections';

  @override
  String get todayTrips => 'Today\'s trips';

  @override
  String get myTrips => 'My trips';

  @override
  String get noActionAvailable => 'No action available';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'Arabic';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsOn => 'On';

  @override
  String get confirm => 'Confirm';

  @override
  String get details => 'Details';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusQuoted => 'Quoted';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusAssigned => 'Assigned to truck';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDriverEnRoute => 'Driver en route to pickup';

  @override
  String get statusAtPickup => 'At pickup';

  @override
  String get statusLoaded => 'Loaded';

  @override
  String get statusInTransit => 'In transit';

  @override
  String get statusAtDropoff => 'At drop-off';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusPending => 'Awaiting collection';

  @override
  String get statusCollected => 'Collected';

  @override
  String get statusSettled => 'Settled';

  @override
  String get statusShort => 'Cash shortfall';

  @override
  String get statusRefused => 'Refused';

  @override
  String get statusReturned => 'Returned';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get ticketOpen => 'Open';

  @override
  String get ticketAnswered => 'Answered';

  @override
  String get ticketClosed => 'Closed';

  @override
  String get noCompanyTitle => 'Account not linked to a company';

  @override
  String get noCompanyBody =>
      'You are signed in, but your account is not linked to a company on ZCargo. Orders, shipments and the wallet all need one.';

  @override
  String get noCompanyHint =>
      'Contact support or your company admin to link the account, then sign in again.';

  @override
  String get signedInAs => 'Signed in as';

  @override
  String collectionsCount(int count) {
    return '$count collections';
  }

  @override
  String get driverStageScheduled => 'Scheduled';

  @override
  String get driverStageAssigned => 'Assigned to you';

  @override
  String get driverStageEnRoute => 'Heading to pickup';

  @override
  String get driverStageAtPickup => 'At pickup';

  @override
  String get driverStageLoaded => 'Loaded';

  @override
  String get driverStageInTransit => 'In transit';

  @override
  String get driverStageAtDropoff => 'At drop-off';

  @override
  String get driverStageDelivered => 'Delivered';

  @override
  String get driverStageCompleted => 'Completed';

  @override
  String get driverStageClosed => 'Closed';

  @override
  String get driverStageCancelled => 'Cancelled';

  @override
  String get driverStageFailed => 'Failed';

  @override
  String get driverActionEnRoute => 'Accept and move';

  @override
  String get driverActionAtPickup => 'Reached pickup';

  @override
  String get driverActionLoaded => 'Loaded';

  @override
  String get driverActionStart => 'Start trip';

  @override
  String get driverActionAtDropoff => 'Reached drop-off';

  @override
  String get driverActionDelivered => 'Confirm delivery';

  @override
  String get driverActionFailed => 'Trip failed';

  @override
  String get driverActionCancel => 'Cancel';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsNameUnset => 'Name not set';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsPhone => 'Phone';

  @override
  String get settingsPhoneMissing => 'Not added';

  @override
  String get settingsSectionService => 'Service';

  @override
  String get settingsAddresses => 'Saved addresses';

  @override
  String get settingsAddressesSubtitle => 'Pickup and drop-off';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String settingsUnread(int count) {
    return '$count unread';
  }

  @override
  String get settingsNoNew => 'Nothing new';

  @override
  String get settingsNotifPrefs => 'Notification preferences';

  @override
  String get settingsNotifPrefsSubtitle => 'Choose what reaches you';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSupportSubtitle => 'Tickets and follow-up';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsGuide => 'App guide';

  @override
  String get settingsGuideSubtitle => 'How it works, images and licences';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageValue => 'Arabic';

  @override
  String get settingsAbout => 'About ZCargo';

  @override
  String get settingsAboutSubtitle => 'Version 1.0.0';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get clientHomeGreeting => 'Welcome';

  @override
  String clientHomeGreetingName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get clientHomePrompt => 'What do you need to ship today?';

  @override
  String get clientHomeServices => 'Services';

  @override
  String get clientHomeHeroFallback => 'Freight and transport services';

  @override
  String get clientHomeServiceFurniture => 'Furniture moving';

  @override
  String get clientHomeServiceFurnitureSub => 'Door to door';

  @override
  String get clientHomeServiceGovernorates => 'Inter-city shipping';

  @override
  String get clientHomeServiceGovernoratesSub => 'Between all governorates';

  @override
  String get clientHomeServiceParcel => 'Parcel shipping';

  @override
  String get clientHomeServiceParcelSub => 'Small parcels';

  @override
  String get clientHomeServiceFreight => 'Freight shipping';

  @override
  String get clientHomeServiceFreightSub => 'Commercial loads';

  @override
  String get clientHomeServiceTracking => 'Track shipment';

  @override
  String get clientHomeServiceTrackingSub => 'Live location';

  @override
  String get clientHomeServiceSupport => 'Support';

  @override
  String get clientHomeServiceSupportSub => 'Talk to us';

  @override
  String get clientHomeIntlShipping => 'International shipping';

  @override
  String get clientHomeIntlShippingSub =>
      'To and from Egypt - Incoterms and lead time';

  @override
  String get clientHomeOrderNow => 'Order a shipment now';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusOnTrip => 'On a trip';

  @override
  String get statusActive => 'Active';

  @override
  String get statusSuspended => 'Suspended';
}
