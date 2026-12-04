class BelyProfile {
  const BelyProfile({required this.id, required this.name, required this.role});
  final String id;
  final String name;
  final String role;
  factory BelyProfile.fromMap(Map<String, dynamic> map) => BelyProfile(
        id: map['id'] as String,
        name: (map['full_name'] as String?) ?? 'Pessoa Bely',
        role: (map['role'] as String?) ?? 'client',
      );
}

class Salon {
  const Salon({required this.id, required this.name, required this.city, required this.category, required this.imageUrl, this.address = '', this.whatsappPhone = '', this.distanceKm});
  final String id, name, city, category, imageUrl, address, whatsappPhone;
  final double? distanceKm;
  factory Salon.fromMap(Map<String, dynamic> map, {double? distanceKm}) => Salon(
        id: map['id'].toString(), name: map['name'] as String,
        city: (map['city'] as String?) ?? '', category: (map['category'] as String?) ?? 'Beleza',
        imageUrl: (map['image_url'] as String?) ?? '', address: (map['address'] as String?) ?? '', whatsappPhone: (map['whatsapp_phone'] as String?) ?? '', distanceKm: distanceKm,
      );
}

class SalonService {
  const SalonService({required this.id, required this.salonId, required this.name, required this.price, required this.durationMinutes});
  final String id, salonId, name;
  final double price;
  final int durationMinutes;
  factory SalonService.fromMap(Map<String, dynamic> map) => SalonService(
        id: map['id'].toString(), salonId: map['salon_id'].toString(), name: map['name'] as String,
        price: (map['price'] as num).toDouble(), durationMinutes: map['duration_minutes'] as int,
      );
}

class SalonSlot {
  const SalonSlot({required this.id, required this.startsAt});
  final String id;
  final DateTime startsAt;
  factory SalonSlot.fromMap(Map<String, dynamic> map) => SalonSlot(id: map['id'].toString(), startsAt: DateTime.parse(map['starts_at'] as String).toLocal());
}

class BelyAppointment {
  const BelyAppointment({required this.id, required this.status, required this.startsAt, required this.price, required this.service, required this.salon, required this.clientName, required this.durationMinutes});
  final String id, status, service, salon, clientName;
  final DateTime startsAt;
  final double price;
  final int durationMinutes;
  factory BelyAppointment.fromMap(Map<String, dynamic> map) => BelyAppointment(
        id: map['id'].toString(), status: map['status'] as String,
        startsAt: DateTime.parse(map['starts_at'] as String).toLocal(), price: (map['price'] as num).toDouble(),
        service: (map['service_name'] as String?) ?? 'Atendimento', salon: (map['salon_name'] as String?) ?? 'Salão Bely',
        clientName: (map['client_name'] as String?) ?? 'Cliente', durationMinutes: (map['duration_minutes'] as int?) ?? 60,
      );
}
