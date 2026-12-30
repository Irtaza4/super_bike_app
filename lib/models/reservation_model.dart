import 'bike_model.dart';

class ReservationModel {
  final String referenceCode;
  final BikeModel bike;
  final BikeColorOption colorOption;
  final String bikeAssetPath;
  final String deliveryMode;
  final String scheduleLabel;
  final String paymentMethod;
  final int depositAmount;
  final DateTime createdAt;

  const ReservationModel({
    required this.referenceCode,
    required this.bike,
    required this.colorOption,
    required this.bikeAssetPath,
    required this.deliveryMode,
    required this.scheduleLabel,
    required this.paymentMethod,
    this.depositAmount = 500,
    required this.createdAt,
  });
}
