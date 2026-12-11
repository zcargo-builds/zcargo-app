import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/uploads_api.dart';
import '../../../core/result/result.dart';
import '../../../core/di/locator.dart';
import '../../../core/format/order_number.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/image_slot.dart';
import '../../../core/widgets/route_line.dart';
import '../../../core/widgets/stat_strip.dart';
import '../../../core/widgets/state_strip.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/device/battery_monitor.dart';
import '../../../core/offline/offline_queue.dart';
import '../../../core/offline/secure_queue_storage.dart';
import '../cubit/driver_trips_cubit.dart';
import '../data/driver_action_sync.dart';
import '../data/driver_cod_repository.dart';
import '../../client/data/client_repository.dart';
import '../model/driver_photos.dart';
import '../model/driver_stage.dart';
import '../model/driver_trip.dart';
import 'driver_sheets.dart';
import 'location_sharing_card.dart';
import 'driver_widgets.dart';
import '../../uploads/view/upload_cards.dart';
import '../../uploads/view/upload_widgets.dart';
import '../../trips/view/tracking_page.dart';

DriverCodRepository _codRepo() => GetIt.I.isRegistered<DriverCodRepository>()
    ? GetIt.I<DriverCodRepository>()
    : ApiDriverCodRepository(locator<ApiClient>());

class DriverTripDetailPage extends StatefulWidget {
  const DriverTripDetailPage({required this.tripId, super.key});

  final String tripId;

  @override
  State<DriverTripDetailPage> createState() => _DriverTripDetailPageState();
}

class _DriverTripDetailPageState extends State<DriverTripDetailPage> {
  bool _codDone = false;
  ApiException? _codError;
  String? _banner;

  late final OfflineQueue _queue = OfflineQueue(storage: SecureQueueStorage());
  late final DriverActionSync _sync = DriverActionSync(locator<ApiClient>(), _queue, uploader: _uploadProof);
  int _pending = 0;
  bool _reporting = false;
  bool _syncing = false;
  String? _battery;
  String? _customerPhone;
  String? _customerName;
  bool _calling = false;
  bool _contactTried = false;

  /// بيانات المستلم تُقرأ مرة عند فتح الرحلة، بسبب مكتوب ومسجّل في سجل الوصول،
  /// لأن السواق لازم يعرف بيكلم مين قبل ما يوصل.
  Future<void> _loadContact(String orderId) async {
    // بيانات المستلم مساعدة: لو القراءة فشلت الشاشة تكمل عادي.
    if (!GetIt.I.isRegistered<ApiClient>()) return;
    Result<Map<String, dynamic>> result;
    try {
      result = await locator<ApiClient>()
          .getJson(Endpoints.orderPii(orderId), query: {'reason': 'driver_trip_view'});
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final json = result.valueOrNull;
    setState(() {
      _customerName = (asString(json, ['recipient_name', 'recipientName']) ?? '').trim().isEmpty
          ? null
          : (asString(json, ['recipient_name', 'recipientName']) ?? '').trim();
      _customerPhone = (asString(json, ['recipient_phone', 'recipientPhone']) ?? '').trim().isEmpty
          ? null
          : (asString(json, ['recipient_phone', 'recipientPhone']) ?? '').trim();
    });
  }

  /// الاتصال بعميل الشحنة. الرقم مشفر في الخادم، فبيتقرأ من
  /// `/v1/orders/:id/pii` بسبب مكتوب وبيتسجل في سجل الوصول.
  Future<void> _callCustomer(DriverTrip trip) async {
    final orderId = trip.orderId;
    if (orderId == null || orderId.isEmpty) {
      setState(() => _banner = 'الرحلة مش مربوطة بطلب، فمفيش رقم عميل.');
      return;
    }
    setState(() {
      _calling = true;
      _banner = null;
    });
    final result = await locator<ApiClient>()
        .getJson(Endpoints.orderPii(orderId), query: {'reason': 'driver_call_customer'});
    if (!mounted) return;
    final phone = (asString(result.valueOrNull, ['recipient_phone', 'recipientPhone']) ?? '').trim();
    setState(() {
      _calling = false;
      _customerPhone = phone.isEmpty ? null : phone;
    });
    if (phone.isEmpty) {
      setState(() => _banner = 'مفيش رقم مسجل لعميل الشحنة دي.');
      return;
    }
    final launched = await launchUrl(Uri(scheme: 'tel', path: phone), mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!launched) setState(() => _banner = 'مش قادر يفتح لوحة الاتصال. الرقم: $phone');
  }

  @override
  void initState() {
    super.initState();
    _syncPending();
    _checkBattery();
  }

  /// يرفع صورة إثبات محفوظة على الجهاز عبر presign ثم PUT ثم confirm.
  Future<Result<String>> _uploadProof(QueuedAttachment attachment) async {
    try {
      final bytes = await File(attachment.localPath).readAsBytes();
      if (bytes.isEmpty) {
        return const Err(ApiException(code: 'file_missing', message: 'file_missing'));
      }
      return await locator<UploadsApi>().upload(
        kind: UploadKind.pickupPhoto,
        contentType: attachment.contentType,
        bytes: bytes,
        fileName: attachment.fileName,
        tripId: attachment.tripId,
      );
    } on FileSystemException {
      return const Err(ApiException(code: 'file_missing', message: 'file_missing'));
    } on UnsupportedError {
      // المنصة دي ما عندهاش ملفات محلية (ويب) — الصورة تفضل مستنية.
      return const Err(ApiException(code: 'file_missing', message: 'file_missing'));
    }
  }

  /// تحذير بطارية منخفضة قبل ما التطبيق يقفل في نص الرحلة.
  Future<void> _checkBattery() async {
    final reading = await DeviceBatteryMonitor().read();
    if (!mounted) return;
    final warning = batteryWarning(reading);
    if (warning != null) setState(() => _battery = warning);
  }

  /// أي إجراء اتسجل والشبكة مقطوعة بيتبعت هنا. الباقي بيفضل في الطابور.
  Future<void> _syncPending() async {
    if (_syncing) return;
    int waiting;
    try {
      waiting = await _queue.length;
    } catch (_) {
      return; // التخزين الآمن غير متاح على المنصة دي — نكمل بدون طابور.
    }
    if (waiting == 0) {
      if (mounted) setState(() => _pending = 0);
      return;
    }
    if (!mounted) return;
    setState(() {
      _syncing = true;
      _pending = waiting;
    });
    final FlushReport report;
    try {
      report = await _sync.flush();
    } catch (_) {
      if (mounted) setState(() => _syncing = false);
      return;
    }
    if (!mounted) return;
    setState(() {
      _syncing = false;
      _pending = report.remaining;
      if (report.sent > 0) _banner = null;
    });
    if (report.sent > 0) {
      await context.read<DriverTripsCubit>().refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).tripSyncedActions(report.sent))),
      );
    }
  }

  String _hero(DriverTrip t) => switch (t.status) {
        'at_pickup' || 'loaded' => DriverPhotos.loading,
        'driver_en_route' || 'in_transit' => DriverPhotos.highway,
        'at_dropoff' || 'delivered' || 'completed' => DriverPhotos.parcels,
        'failed' || 'cancelled' => DriverPhotos.cab,
        _ => DriverPhotos.trailerNight,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<DriverTripsCubit, DriverTripsState>(
      builder: (context, state) {
        final trip = state.byId(widget.tripId);
        final orderIdForContact = trip?.orderId;
        if (!_contactTried && orderIdForContact != null && orderIdForContact.isNotEmpty) {
          _contactTried = true;
          WidgetsBinding.instance.addPostFrameCallback((_) => _loadContact(orderIdForContact));
        }
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.tripNotFound)),
          );
        }
        return Scaffold(
          backgroundColor: Tokens.surfaceMuted,
          body: ListView(
            padding: const EdgeInsets.only(bottom: 140),
            children: [
              Stack(
                children: [
                  ZcImageSlot(
                    image: _hero(trip),
                    height: 230,
                    radius: 0,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 44),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // نفس رقم الطلب اللي العميل شايفه (ZC-…) مش رقم الرحلة.
                                Text(
                                    orderNumber(trip.orderId ?? trip.id,
                                        clientReference: trip.orderReference),
                                    style: Tokens.h1.copyWith(color: Colors.white),
                                    textDirection: TextDirection.ltr),
                                if (trip.cargo != null)
                                  Text(trip.cargo!, style: Tokens.body.copyWith(color: Colors.white70)),
                              ],
                            ),
                          ),
                          DriverStatusChip(status: trip.status),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(Tokens.s2),
                      child: CircleAvatar(
                        backgroundColor: Colors.black38,
                        child: IconButton(
                          tooltip: 'رجوع',
                          icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 192, left: Tokens.s4, right: Tokens.s4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: Tokens.s4, horizontal: Tokens.s2),
                      decoration: BoxDecoration(
                        color: Tokens.surface,
                        borderRadius: BorderRadius.circular(Tokens.rLg),
                        boxShadow: Tokens.shadowLifted,
                      ),
                      child: ZcStatStrip(stats: tripStats(trip)),
                    ),
                  ),
                  const SizedBox(height: 282, width: double.infinity),
                ],
              ),
              const SizedBox(height: Tokens.s3),
              ..._strips(trip),
              _Card(
                title: l10n.tripRoute,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RouteLine(pickup: trip.pickupAddress ?? '—', dropoff: trip.dropoffAddress ?? '—'),
                    if (trip.pickupWindowStart != null) ...[
                      const SizedBox(height: Tokens.s3),
                      Row(
                        children: [
                          const Icon(Icons.event_outlined, size: 18, color: Tokens.inkSoft),
                          const SizedBox(width: Tokens.s2),
                          Expanded(
                            child: Text(
                              'التحميل المجدول: ${fmtWindow(trip.pickupWindowStart!)}',
                              style: Tokens.body.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_customerName != null || _customerPhone != null) ...[
                      const SizedBox(height: Tokens.s3),
                      Row(
                        children: [
                          const Icon(Icons.person_pin_circle_outlined, size: 18, color: Tokens.inkSoft),
                          const SizedBox(width: Tokens.s2),
                          Expanded(
                            child: Text(
                              'المستلم: ${_customerName ?? 'بدون اسم'}'
                              '${_customerPhone == null ? '' : ' · $_customerPhone'}',
                              style: Tokens.body,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: Tokens.s3),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TrackingPage(
                              tripId: trip.id,
                              navigation: true,
                              overlay: DriverNavInfoCard(
                                reference: trip.orderReference,
                                recipientName: _customerName,
                                recipientPhone: _customerPhone,
                                address: trip.dropoffAddress,
                                cargo: trip.cargo,
                                window: trip.pickupWindowStart == null
                                    ? null
                                    : 'التحميل ${fmtWindow(trip.pickupWindowStart!)}',
                                price: trip.fareAmount,
                              ),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.navigation_outlined, size: 18),
                        label: Text(l10n.tripStartNav),
                      ),
                    ),
                    const SizedBox(height: Tokens.s2),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final dest = (trip.dropoffAddress ?? '').trim();
                          if (dest.isEmpty) return;
                          launchUrl(
                            Uri.https('www.google.com', '/maps/dir/', {
                              'api': '1',
                              'destination': dest,
                              if ((trip.pickupAddress ?? '').trim().isNotEmpty) 'origin': trip.pickupAddress!.trim(),
                            }),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text('افتح في خرائط جوجل'),
                      ),
                    ),
                    const SizedBox(height: Tokens.s2),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: _calling ? null : () => _callCustomer(trip),
                        icon: const Icon(Icons.call_outlined, size: 18),
                        label: Text(
                          _customerPhone == null ? 'اتصل بالعميل' : 'اتصل بالعميل · $_customerPhone',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _Card(
                title: l10n.tripTruck,
                child: Row(
                  children: [
                    _TruckThumb(truckClass: trip.truckClass),
                    const SizedBox(width: Tokens.s3),
                    Expanded(
                      child: Text(trip.truckClass ?? l10n.tripTruckUnset, style: Tokens.h3),
                    ),
                    if (trip.truckPlate != null) PlateChip(plate: trip.truckPlate!),
                  ],
                ),
              ),
              if (!trip.isException)
                _Card(title: l10n.tripStages, child: StageStepper(status: trip.status)),
              if (!_isTerminal(trip.status))
                _Card(
                  title: l10n.tripShareLocation,
                  child: LocationSharingCard(tripId: trip.id, active: !_isTerminal(trip.status)),
                ),
              if (!trip.isException)
                _Card(title: l10n.tripPickupProof, child: PickupProofCard(tripId: trip.id)),
            ],
          ),
          bottomNavigationBar: _ActionBar(
            trip: trip,
            busy: state.busy,
            codDone: _codDone,
            onAdvance: (to) => _advance(context, trip, to),
            onFail: () => _fail(context, trip),
            onCollect: () => _collect(context, trip),
            onRefuse: () => _refuse(context, trip),
            onIssue: () => _reportIssue(context, trip),
          ),
        );
      },
    );
  }

  List<Widget> _strips(DriverTrip trip) {
    final l10n = AppLocalizations.of(context);
    return [
      if (_battery != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: ZcStateStrip(
            title: _battery!,
            icon: Icons.battery_alert_outlined,
            tone: IconTone.warning,
          ),
        ),
      if (_pending > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: Container(
            padding: const EdgeInsets.all(Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.warningSoft,
              borderRadius: BorderRadius.circular(Tokens.rMd),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_off_outlined, size: 18, color: Tokens.warning),
                const SizedBox(width: Tokens.s2),
                Expanded(
                  child: Text(
                    l10n.tripPendingActions(_pending),
                    style: Tokens.caption.copyWith(color: Tokens.warning),
                  ),
                ),
                TextButton(
                  onPressed: _syncing ? null : _syncPending,
                  child: Text(_syncing ? '...' : l10n.tripSyncNow),
                ),
              ],
            ),
          ),
        ),
      if (_banner != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: ZcStateStrip(
            title: _banner!, icon: Icons.error_outline, tone: IconTone.danger,
          ),
        ),
      if (trip.isException)
        Padding(
          padding: EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: ZcStateStrip(
            title: l10n.tripClosed,
            message: l10n.tripClosedMsg,
            icon: Icons.lock_outline,
            tone: IconTone.danger,
          ),
        ),
      if (trip.isDone && trip.codOutstanding && !_codDone)
        Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: ZcStateStrip(
            title: l10n.tripCollectTitle(fmtMoney(trip.codAmount)),
            message: l10n.tripCollectMsg,
            icon: Icons.payments_outlined,
            tone: IconTone.warning,
          ),
        ),
      if (_codDone)
        Padding(
          padding: EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: ZcStateStrip(title: l10n.tripCollectionRecorded, icon: Icons.check_circle_outline, tone: IconTone.success),
        ),
      if (_codError != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
          child: ZcStateStrip(
            title: _codError!.isForbidden ? l10n.tripNotAuthorized : l10n.tripCollectFailed,
            message: _codError!.isForbidden
                ? l10n.tripHandCash
                : _codError!.message,
            icon: Icons.lock_outline,
            tone: IconTone.danger,
          ),
        ),
    ];
  }

  Future<void> _advance(BuildContext context, DriverTrip trip, String to) async {
    final cubit = context.read<DriverTripsCubit>();
    String? note;
    QueuedAttachment? proof;
    if (to == 'delivered') {
      final result = await showDeliveryProofSheet(context, reference: trip.orderReference);
      if (result == null) return;
      note = result.note;
      final path = result.photoPath;
      if (path != null) {
        proof = QueuedAttachment(
          kind: 'pickup_photo',
          contentType: mimeForFileName(result.photoName ?? path),
          sizeBytes: result.photoBytes,
          localPath: path,
          fileName: result.photoName,
          tripId: trip.id,
        );
      }
    }
    if (proof != null) {
      // الصورة لازم تترفع قبل الانتقال، فالطابور هو المسار الوحيد اللي يضمن الترتيب.
      await _queueOffline(trip.id, to, note, proof: proof);
      return;
    }
    final err = await cubit.advance(trip.id, to, note: note);
    if (!mounted) return;
    if (err != null && err.code == 'network_unavailable') {
      await _queueOffline(trip.id, to, note);
      return;
    }
    setState(() => _banner = err == null ? null : _describe(err));
  }

  /// الشبكة قطعت في نص الإجراء: نسجله على الجهاز بدل ما السواق يضيع الشغل.
  Future<void> _queueOffline(String tripId, String to, String? note, {QueuedAttachment? proof}) async {
    try {
      await _sync.enqueueTransition(tripId, to, note: note, proof: proof);
    } catch (_) {
      if (!mounted) return;
      setState(() => _banner = AppLocalizations.of(context).tripOfflineQueueFailed);
      return;
    }
    if (!mounted) return;
    setState(() {
      _pending = _pending + 1;
      _banner = proof == null
          ? AppLocalizations.of(context).tripOfflineQueued(to)
          : AppLocalizations.of(context).tripOfflineQueuedProof(to);
    });
    // نحاول الإرسال على طول: لو الشبكة رجعت خلاص، الصورة تترفع والانتقال يتم.
    await _syncPending();
  }

  /// مشكلة في الطريق: تذكرة دعم للمشغّل مربوطة بالرحلة، من غير ما تغيّر حالة الرحلة.
  Future<void> _reportIssue(BuildContext context, DriverTrip trip) async {
    if (_reporting) return;
    final issue = await showTripIssueSheet(context, reference: trip.orderReference);
    if (!mounted || issue == null) return;
    final ticket = tripIssueTicket(issue: issue, reference: trip.orderReference, tripId: trip.id);
    _reporting = true;
    final result = await locator<ClientRepository>().createTicket(
      subject: ticket.subject,
      body: ticket.body,
      orderId: trip.orderId,
    );
    _reporting = false;
    if (!mounted) return;
    final error = result.errorOrNull;
    ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(
      content: Text(error == null ? AppLocalizations.of(this.context).tripIssueSent : AppLocalizations.of(this.context).tripIssueFailed(error.code)),
    ));
  }

  Future<void> _fail(BuildContext context, DriverTrip trip) async {
    final cubit = context.read<DriverTripsCubit>();
    final reason = await showFailureSheet(context);
    if (reason == null) return;
    final err = await cubit.advance(trip.id, 'failed', note: reason);
    if (!mounted) return;
    if (err != null && err.code == 'network_unavailable') {
      await _queueOffline(trip.id, 'failed', reason);
      return;
    }
    setState(() => _banner = err == null ? null : _describe(err));
  }

  Future<void> _collect(BuildContext context, DriverTrip trip) async {
    final amount = await showCodCollectSheet(context, expected: trip.codAmount ?? 0, reference: trip.orderReference);
    if (amount == null) return;
    final res = await _codRepo().collect(tripId: trip.id, collected: amount);
    if (!mounted) return;
    setState(() {
      _codError = res.errorOrNull;
      _codDone = res.isSuccess;
    });
  }

  Future<void> _refuse(BuildContext context, DriverTrip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).tripRefuseTitle),
        content: Text(AppLocalizations.of(context).tripRefuseBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(AppLocalizations.of(context).tripBack)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(AppLocalizations.of(context).tripConfirmRefuse)),
        ],
      ),
    );
    if (ok != true) return;
    final res = await _codRepo().refuse(tripId: trip.id, note: 'العميل رفض الدفع');
    if (!mounted) return;
    setState(() {
      _codError = res.errorOrNull;
      if (res.isSuccess) _banner = AppLocalizations.of(context).tripRefusalRecorded;
    });
  }

  String _describe(ApiException e) {
    if (e.code.startsWith('invalid_transition')) return AppLocalizations.of(context).tripErrTransition;
    if (e.code == 'network_unavailable') return AppLocalizations.of(context).tripErrNetwork;
    if (e.isForbidden) return AppLocalizations.of(context).tripErrForbidden;
    return e.message;
  }
}

bool _isTerminal(String status) =>
    const {'delivered', 'completed', 'closed', 'cancelled', 'failed'}.contains(status);

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, 0, Tokens.s4, Tokens.s3),
      child: Container(
        width: double.infinity,
        padding: Tokens.cardPadding,
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.rLg),
          border: Border.all(color: Tokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Tokens.overline.copyWith(color: Tokens.inkFaint)),
            const SizedBox(height: Tokens.s3),
            child,
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.trip,
    required this.busy,
    required this.codDone,
    required this.onAdvance,
    required this.onFail,
    required this.onCollect,
    required this.onRefuse,
    required this.onIssue,
  });

  final DriverTrip trip;
  final bool busy;
  final bool codDone;
  final ValueChanged<String> onAdvance;
  final VoidCallback onFail;
  final VoidCallback onCollect;
  final VoidCallback onRefuse;
  final VoidCallback onIssue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = DriverStage.next(trip.status);
    final needsCollect = trip.isDone && trip.codOutstanding && !codDone;
    if (next == null && !needsCollect) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s3, Tokens.s4, Tokens.s3),
      decoration: const BoxDecoration(
        color: Tokens.surface,
        border: Border(top: BorderSide(color: Tokens.line)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: busy ? null : (needsCollect ? onCollect : () => onAdvance(next!)),
                child: busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(needsCollect ? l10n.tripRecordCollection(fmtMoney(trip.codAmount)) : DriverStage.actionLabel(AppLocalizations.of(context), next!)),
              ),
            ),
            if (needsCollect)
              TextButton(
                onPressed: busy ? null : onRefuse,
                child: Text(l10n.tripCustomerRefused, style: Tokens.caption.copyWith(color: Tokens.danger, fontWeight: FontWeight.w700)),
              ),
            if (DriverStage.canFail(trip.status))
              TextButton(
                onPressed: busy ? null : onFail,
                child: Text(l10n.tripCouldNotComplete, style: Tokens.caption.copyWith(color: Tokens.danger, fontWeight: FontWeight.w700)),
              ),
            TextButton(
              onPressed: busy ? null : onIssue,
              child: Text(l10n.tripRoadIssue, style: Tokens.caption.copyWith(color: Tokens.warning, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TruckThumb extends StatelessWidget {
  const _TruckThumb({this.truckClass});

  final String? truckClass;

  @override
  Widget build(BuildContext context) {
    final asset = DriverPhotos.truckThumb(truckClass);
    if (asset == null) {
      return const ZcIconTile(icon: Icons.local_shipping_outlined, tone: IconTone.neutral);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(Tokens.rMd),
      child: Image.asset(
        asset,
        width: 64,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ZcIconTile(icon: Icons.local_shipping_outlined, tone: IconTone.neutral),
      ),
    );
  }
}

/// موعد التحميل في توقيت الجهاز (القاهرة عند المستخدم المصري): يوم/شهر ساعة:دقيقة.
String fmtWindow(DateTime d) {
  final local = d.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)} ${two(local.hour)}:${two(local.minute)}';
}
