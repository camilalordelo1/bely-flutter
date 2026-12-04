import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/bely_repository.dart';
import '../models.dart';

class AuthState {
  const AuthState({this.user, this.profile, this.loading = false, this.error});
  final User? user;
  final BelyProfile? profile;
  final bool loading;
  final String? error;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.repo) : super(const AuthState(loading: true));
  final BelyRepository repo;
  Future<void> restoreSession() async {
    final user = repo.client.auth.currentUser;
    if (user == null) { emit(const AuthState()); return; }
    await _loadProfile(user);
  }
  Future<void> signIn(String email, String password) async {
    emit(const AuthState(loading: true));
    try { await repo.signIn(email, password); await _loadProfile(repo.client.auth.currentUser!); }
    catch (e) { emit(AuthState(error: _message(e))); }
  }
  Future<void> signUp(String email, String password, String name, String role) async {
    emit(const AuthState(loading: true));
    try {
      await repo.signUp(email, password, name, role);
      final user = repo.client.auth.currentUser;
      if (user == null) { emit(const AuthState(error: 'Confirme seu e-mail para entrar.')); return; }
      await _loadProfile(user);
    } catch (e) { emit(AuthState(error: _message(e))); }
  }
  Future<void> finishProfile(String name, String role) async {
    emit(AuthState(user: state.user, loading: true));
    try { await repo.saveProfile(name, role); await _loadProfile(repo.client.auth.currentUser!); }
    catch (e) { emit(AuthState(user: state.user, error: _message(e))); }
  }
  Future<void> logout() async { await repo.signOut(); emit(const AuthState()); }
  Future<void> _loadProfile(User user) async {
    final profile = await repo.getProfile(user.id);
    emit(AuthState(user: user, profile: profile));
  }
  String _message(Object e) => e is AuthException ? e.message : 'Não foi possível concluir. Confira os dados e tente novamente.';
}

class DiscoveryState { const DiscoveryState({this.salons = const [], this.loading = false, this.error, this.nearby = false}); final List<Salon> salons; final bool loading, nearby; final String? error; }
class DiscoveryCubit extends Cubit<DiscoveryState> {
  DiscoveryCubit(this.repo) : super(const DiscoveryState());
  final BelyRepository repo;
  Future<List<SalonService>> services(String salonId) => repo.services(salonId);
  Future<List<SalonSlot>> slots(String salonId, String serviceId) => repo.availableSlots(salonId, serviceId);
  Future<void> book(Salon salon, SalonService service, SalonSlot slot) => repo.book(salon: salon, service: service, slot: slot);
  Future<void> load({bool nearby = false}) async {
    emit(DiscoveryState(salons: state.salons, loading: true, nearby: nearby));
    try {
      Position? position;
      if (nearby) {
        if (!await Geolocator.isLocationServiceEnabled()) throw Exception('Ative a localização do celular para buscar por distância.');
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) throw Exception('Permissão de localização não concedida.');
        position = await Geolocator.getCurrentPosition();
      }
      final salons = await repo.findSalons(lat: position?.latitude, lon: position?.longitude);
      emit(DiscoveryState(salons: salons, nearby: nearby));
    } catch (e) { emit(DiscoveryState(salons: state.salons, error: e.toString().replaceFirst('Exception: ', ''), nearby: nearby)); }
  }
}

class AppointmentsState { const AppointmentsState({this.items = const [], this.loading = false, this.error}); final List<BelyAppointment> items; final bool loading; final String? error; }
class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit(this.repo, this.profile) : super(const AppointmentsState());
  final BelyRepository repo; final BelyProfile profile;
  Future<void> load() async { emit(AppointmentsState(items: state.items, loading: true)); try { emit(AppointmentsState(items: await repo.appointments(profile))); } catch (e) { emit(AppointmentsState(error: e.toString())); } }
  Future<void> setStatus(String id, String status) async { await repo.updateAppointment(id, status); await load(); }
}

class SalonState { const SalonState({this.salon, this.services = const [], this.slots = const [], this.loading = false, this.error}); final Map<String,dynamic>? salon; final List<SalonService> services; final List<SalonSlot> slots; final bool loading; final String? error; }
class SalonCubit extends Cubit<SalonState> {
  SalonCubit(this.repo, this.profile) : super(const SalonState());
  final BelyRepository repo; final BelyProfile profile;
  Future<void> load() async { if (profile.role != 'salon') return; emit(SalonState(salon: state.salon, services: state.services, slots: state.slots, loading: true)); try { final salon = await repo.mySalon(); final services = salon == null ? <SalonService>[] : await repo.ownerServices(salon['id'].toString()); final slots = salon == null ? <SalonSlot>[] : await repo.ownerSlots(salon['id'].toString()); emit(SalonState(salon: salon, services: services, slots: slots)); } catch(e) { emit(SalonState(salon: state.salon, services: state.services, slots: state.slots, error: e.toString())); } }
  Future<void> saveSalon({String? id, required String name, required String category, required String city, required String address, required String imageUrl, required String whatsappPhone, double? latitude, double? longitude}) async { await repo.saveSalon(id: id, name: name, category: category, city: city, address: address, imageUrl: imageUrl, whatsappPhone: whatsappPhone, latitude: latitude, longitude: longitude); await load(); }
  Future<void> addService(String name, double price, int minutes) async { await repo.addService(state.salon!['id'].toString(), name, price, minutes); await load(); }
  Future<void> updateService(String id, String name, double price, int minutes) async { await repo.updateService(id, name, price, minutes); await load(); }
  Future<void> addSlot(String serviceId, DateTime at) async { await repo.addSlot(state.salon!['id'].toString(), serviceId, at); await load(); }
  Future<void> deleteSlot(String id) async { await repo.deleteSlot(id); await load(); }
  Future<void> removeService(String id) async { await repo.deleteService(id); await load(); }
}
