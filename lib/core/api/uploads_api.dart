import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../result/result.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// أنواع الملفات المدعومة في الـAPI.
enum UploadKind { driverDocument, truckDocument, partnerDocument, pickupPhoto, pickupVideo }

const _kindNames = {
  UploadKind.driverDocument: 'driver_document',
  UploadKind.truckDocument: 'truck_document',
  UploadKind.partnerDocument: 'partner_document',
  UploadKind.pickupPhoto: 'pickup_photo',
  UploadKind.pickupVideo: 'pickup_video',
};

class PresignedUpload {
  const PresignedUpload({
    required this.uploadId,
    required this.url,
    required this.headers,
    required this.storage,
  });

  final String uploadId;
  final String url;
  final Map<String, String> headers;
  final String storage;
}

class UploadedFileInfo {
  const UploadedFileInfo({
    required this.id,
    required this.kind,
    required this.status,
    this.fileName,
    this.mimeType,
    this.createdAt,
  });

  factory UploadedFileInfo.fromJson(Map<String, dynamic> j) => UploadedFileInfo(
        id: j['id'] as String,
        kind: j['kind'] as String? ?? '',
        status: j['status'] as String? ?? '',
        fileName: j['file_name'] as String?,
        mimeType: j['mime_type'] as String?,
        createdAt: j['created_at'] as String?,
      );

  final String id;
  final String kind;
  final String status;
  final String? fileName;
  final String? mimeType;
  final String? createdAt;
}

/// رفع الملفات عبر روابط موقّعة: presign ثم PUT مباشر للتخزين ثم confirm.
/// الـPUT يذهب بعميل Dio منفصل بلا توكين: الرابط الموقّع هو التصريح.
class UploadsApi {
  UploadsApi(this._client);

  final ApiClient _client;
  final Dio _raw = Dio(BaseOptions(validateStatus: (s) => s != null && s < 400));

  Future<Result<PresignedUpload>> presign({
    required UploadKind kind,
    required String contentType,
    required int sizeBytes,
    String? fileName,
    String? docType,
    String? tripId,
    String? truckId,
    double? durationSeconds,
  }) async {
    final res = await _client.postJson('/v1/uploads/presign', body: {
      'kind': _kindNames[kind],
      'contentType': contentType,
      'sizeBytes': sizeBytes,
      if (fileName != null) 'fileName': fileName,
      if (docType != null) 'docType': docType,
      if (tripId != null) 'tripId': tripId,
      if (truckId != null) 'truckId': truckId,
      if (durationSeconds != null) 'durationSeconds': durationSeconds,
    });
    return switch (res) {
      Success(value: final v) => Success(PresignedUpload(
          uploadId: v['uploadId'] as String,
          url: v['url'] as String,
          headers: {for (final e in (v['headers'] as Map).entries) '${e.key}': '${e.value}'},
          storage: v['storage'] as String? ?? 'r2',
        )),
      Err(error: final e) => Err(e),
    };
  }

  Future<Result<void>> putBytes(PresignedUpload up, Uint8List bytes) async {
    try {
      await _raw.put<void>(up.url, data: bytes, options: Options(headers: up.headers));
      return const Success(null);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == null) return Err(ApiException.network(e.message ?? 'network_unavailable'));
      return Err(ApiException.fromBody(e.response?.data, status));
    }
  }

  Future<Result<void>> confirm(String uploadId) async {
    final res = await _client.postJson('/v1/uploads/$uploadId/confirm');
    return switch (res) {
      Success() => const Success(null),
      Err(error: final e) => Err(e),
    };
  }

  /// الدورة الكاملة: presign + PUT + confirm. ترجع رقم الملف.
  Future<Result<String>> upload({
    required UploadKind kind,
    required String contentType,
    required Uint8List bytes,
    String? fileName,
    String? docType,
    String? tripId,
    String? truckId,
    double? durationSeconds,
  }) async {
    final pre = await presign(
      kind: kind,
      contentType: contentType,
      sizeBytes: bytes.length,
      fileName: fileName,
      docType: docType,
      tripId: tripId,
      truckId: truckId,
      durationSeconds: durationSeconds,
    );
    if (pre is Err<PresignedUpload>) return Err(pre.error);
    final up = (pre as Success<PresignedUpload>).value;
    final put = await putBytes(up, bytes);
    if (put is Err<void>) return Err(put.error);
    final ok = await confirm(up.uploadId);
    if (ok is Err<void>) return Err(ok.error);
    return Success(up.uploadId);
  }

  Future<Result<String>> readUrl(String fileId) async {
    final res = await _client.getJson('/v1/uploads/$fileId/url');
    return switch (res) {
      Success(value: final v) => Success(v['url'] as String),
      Err(error: final e) => Err(e),
    };
  }

  Future<Result<List<UploadedFileInfo>>> list({UploadKind? kind, String? tripId}) async {
    final res = await _client.getJson('/v1/uploads', query: {
      if (kind != null) 'kind': _kindNames[kind],
      if (tripId != null) 'tripId': tripId,
    });
    return switch (res) {
      Success(value: final v) => Success([
          for (final f in (v['files'] as List? ?? const []))
            UploadedFileInfo.fromJson(Map<String, dynamic>.from(f as Map)),
        ]),
      Err(error: final e) => Err(e),
    };
  }
}

/// نوع المستند العربي ↔ رمز الـAPI.
/// وثائق طلب الشراكة: ما يُطلب من الشريك قبل الموافقة.
const partnerDocTypes = <String, String>{
  'license': 'رخصة القيادة',
  'national_id': 'البطاقة الوطنية',
  'registration': 'رخصة/ملكية المركبة',
  'vehicle_photo': 'صور المركبة',
};

const driverDocTypes = <String, String>{
  'license': 'رخصة القيادة',
  'registration': 'رخصة السيارة',
  'insurance': 'التأمين',
  'permit': 'التصريح',
  'inspection': 'الفحص',
};
