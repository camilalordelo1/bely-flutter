import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models.dart';

/// Data Provider: toda comunicação com Auth e Postgres fica nesta camada.
class BelyRepository {
  BelyRepository(this.client);
  final SupabaseClient client;

  Future<BelyProfile?> getProfile(String id) async {
    final row = await client.from('profiles').select().eq('id', id).maybeSingle();
    return row == null ? null : BelyProfile.fromMap(row);
  }

  Future<void> signIn(String email, String password) async { await client.auth.signInWithPassword(email: email, password: password); }

  Future<void> signUp(String email, String password, String name, String role) async {
    await client.auth.signUp(email: email, password: password, data: {'full_name': name, 'role': role});
  }

  Future<void> saveProfile(String name, String role) async {
    final user = client.auth.currentUser!;
    await client.from('profiles').upsert({'id': user.id, 'full_name': name, 'role': role});
  }

  Future<List<Salon>> findSalons({double? lat, double? lon}) async {
    final rows = await client.from('salons').select().eq('is_active', true).order('name');
    final salons = rows.map((row) {
      double? km;
      if (lat != null && lon != null && row['latitude'] != null && row['longitude'] != null) {
        km = _distance(lat, lon, (row['latitude'] as num).toDouble(), (row['longitude'] as num).toDouble());
      }
      return Salon.fromMap(row, distanceKm: km);
    }).toList();
    if (lat != null && lon != null) salons.sort((a, b) => (a.distanceKm ?? 99999).compareTo(b.distanceKm ?? 99999));
    return salons;
  }

  Future<List<SalonService>> services(String salonId) async {
    final rows = await client.from('services').select().eq('salon_id', salonId).eq('is_active', true).order('name');
    return rows.map(SalonService.fromMap).toList();
  }

  Future<List<SalonSlot>> availableSlots(String salonId, String serviceId) async {
    final rows = await client.from('available_slots').select('id,starts_at').eq('salon_id', salonId).eq('service_id', serviceId).eq('is_available', true).gte('starts_at', DateTime.now().toUtc().toIso8601String()).order('starts_at').limit(30);
    return rows.map(SalonSlot.fromMap).toList();
  }

  Future<void> book({required Salon salon, required SalonService service, required SalonSlot slot}) async {
    await client.rpc('create_booking', params: {'p_salon_id': salon.id, 'p_service_id': service.id, 'p_slot_id': slot.id});
  }

  Future<List<BelyAppointment>> appointments(BelyProfile profile) async {
    final rows = await client.from('appointments_view').select().eq(profile.role == 'salon' ? 'owner_id' : 'client_id', profile.id).order('starts_at');
    return rows.map(BelyAppointment.fromMap).toList();
  }

  Future<void> updateAppointment(String id, String status) async { await client.from('appointments').update({'status': status}).eq('id', id); }

  Future<Map<String, dynamic>?> mySalon() async => client.from('salons').select().eq('owner_id', client.auth.currentUser!.id).maybeSingle();

  Future<void> saveSalon({String? id, required String name, required String category, required String city, required String address, required String imageUrl, required String whatsappPhone, double? latitude, double? longitude}) async {
    final userId = client.auth.currentUser!.id;
    final payload = <String, dynamic>{'owner_id': userId, 'name': name, 'category': category, 'city': city, 'address': address, 'image_url': imageUrl, 'whatsapp_phone': whatsappPhone, 'is_active': true};
    if (latitude != null) payload['latitude'] = latitude;
    if (longitude != null) payload['longitude'] = longitude;
    if (id == null) { await client.from('salons').insert(payload); }
    else { await client.from('salons').update(payload).eq('id', id); }
  }

  Future<void> addService(String salonId, String name, double price, int minutes) async { await client.from('services').insert({'salon_id': salonId, 'name': name, 'price': price, 'duration_minutes': minutes}); }

  Future<void> updateService(String id, String name, double price, int minutes) async {
    await client.from('services').update({'name': name, 'price': price, 'duration_minutes': minutes}).eq('id', id);
  }

  Future<void> addSlot(String salonId, String serviceId, DateTime startsAt) async { await client.from('available_slots').insert({'salon_id': salonId, 'service_id': serviceId, 'starts_at': startsAt.toUtc().toIso8601String()}); }

  Future<List<SalonService>> ownerServices(String salonId) async {
    final rows = await client.from('services').select().eq('salon_id', salonId).eq('is_active', true).order('name');
    return rows.map(SalonService.fromMap).toList();
  }
  Future<List<SalonSlot>> ownerSlots(String salonId) async {
    final rows = await client.from('available_slots').select('id,starts_at').eq('salon_id', salonId).eq('is_available', true).gte('starts_at', DateTime.now().toUtc().toIso8601String()).order('starts_at').limit(50);
    return rows.map(SalonSlot.fromMap).toList();
  }
  Future<void> deleteSlot(String id) async { await client.from('available_slots').delete().eq('id', id); }

  Future<void> deleteService(String id) async { await client.from('services').update({'is_active': false}).eq('id', id); }
  Future<void> signOut() => client.auth.signOut();

  double _distance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * 0.017453292519943295;
    final dLon = (lon2 - lon1) * 0.017453292519943295;
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(lat1 * 0.017453292519943295) * math.cos(lat2 * 0.017453292519943295) * math.pow(math.sin(dLon / 2), 2);
    return r * 2 * math.asin(math.sqrt(a.clamp(0.0, 1.0)));
  }
}
