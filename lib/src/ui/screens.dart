import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/bely_cubits.dart';
import '../models.dart';
import 'theme.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440), child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _BrandMark(), const SizedBox(height: 28), Text('Vamos conectar o Bely', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 12),
      const Text('O app precisa de um projeto Supabase para autenticação e dados persistentes. Crie o banco usando o arquivo supabase/schema.sql e inicie com as chaves do projeto.'), const SizedBox(height: 16),
      const SelectableText('flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...'),
    ])),)));
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: _BrandMark()));
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(); final _email = TextEditingController(); final _password = TextEditingController();
  bool _newAccount = false; String _role = 'client';
  @override
  void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 430), child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _BrandMark(), const SizedBox(height: 36),
      Text(_newAccount ? 'Seu próximo horário começa aqui.' : 'Um tempo para você.', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8), Text(_newAccount ? 'Crie sua conta para encontrar clientes ou descobrir novos serviços.' : 'Descubra profissionais e salões perto de você.', style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 24),
      if (_newAccount) ...[
        TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Seu nome', prefixIcon: Icon(Icons.person_outline)), validator: (v) => (v == null || v.trim().length < 2) ? 'Digite seu nome.' : null), const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _role, decoration: const InputDecoration(labelText: 'Quero usar o Bely como', prefixIcon: Icon(Icons.spa_outlined)), items: const [DropdownMenuItem(value: 'client', child: Text('Cliente')), DropdownMenuItem(value: 'salon', child: Text('Salão / profissional'))], onChanged: (v) => setState(() => _role = v ?? 'client')), const SizedBox(height: 12),
      ],
      TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.mail_outline)), validator: (v) => (v == null || !v.contains('@')) ? 'Digite um e-mail válido.' : null), const SizedBox(height: 12),
      TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Senha', prefixIcon: Icon(Icons.lock_outline)), validator: (v) => (v == null || v.length < 6) ? 'Use pelo menos 6 caracteres.' : null),
      BlocBuilder<AuthCubit, AuthState>(builder: (context, state) => state.error == null ? const SizedBox(height: 12) : Padding(padding: const EdgeInsets.only(top: 12), child: Text(state.error!, style: const TextStyle(color: Colors.red))),),
      BlocBuilder<AuthCubit, AuthState>(builder: (context, state) => SizedBox(width: double.infinity, height: 52, child: FilledButton(onPressed: state.loading ? null : () { if (!_form.currentState!.validate()) return; final cubit = context.read<AuthCubit>(); if (_newAccount) { cubit.signUp(_email.text.trim(), _password.text, _name.text.trim(), _role); } else { cubit.signIn(_email.text.trim(), _password.text); } }, child: state.loading ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_newAccount ? 'Criar conta' : 'Entrar')))),
      const SizedBox(height: 12), Center(child: TextButton(onPressed: () => setState(() => _newAccount = !_newAccount), child: Text(_newAccount ? 'Já tenho uma conta · Entrar' : 'Ainda não tem conta? Criar agora'))),
    ])))))));
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.initialName, required this.initialRole});
  final String initialName, initialRole;
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}
class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _name; late String _role;
  @override
  void initState() { super.initState(); _name = TextEditingController(text: widget.initialName); _role = widget.initialRole == 'salon' ? 'salon' : 'client'; }
  @override
  void dispose() { _name.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const _BrandMark(), const SizedBox(height: 28), Text('Só falta seu perfil', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 20),
    TextField(controller: _name, decoration: const InputDecoration(labelText: 'Como podemos te chamar?')), const SizedBox(height: 12),
    DropdownButtonFormField(value: _role, items: const [DropdownMenuItem(value: 'client', child: Text('Cliente')), DropdownMenuItem(value: 'salon', child: Text('Salão / profissional'))], onChanged: (v) => setState(() => _role = v ?? 'client')), const SizedBox(height: 16),
    SizedBox(width: double.infinity, child: FilledButton(onPressed: () => context.read<AuthCubit>().finishProfile(_name.text.trim(), _role), child: const Text('Continuar'))),
  ])))));
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.profile}); final BelyProfile profile;
  @override
  State<HomeShell> createState() => _HomeShellState();
}
class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final isSalon = widget.profile.role == 'salon';
    final pages = isSalon ? [SalonHome(profile: widget.profile), AppointmentsScreen(profile: widget.profile), ProfileScreen(profile: widget.profile)] : [ExploreScreen(profile: widget.profile), AppointmentsScreen(profile: widget.profile), ProfileScreen(profile: widget.profile)];
    final labels = isSalon ? const ['Meu salão', 'Agenda', 'Perfil'] : const ['Explorar', 'Agendamentos', 'Perfil'];
    final icons = isSalon ? const [Icons.storefront_outlined, Icons.calendar_month_outlined, Icons.person_outline] : const [Icons.explore_outlined, Icons.calendar_month_outlined, Icons.person_outline];
    return Scaffold(body: IndexedStack(index: _index, children: pages), bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i), destinations: List.generate(3, (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i]))));
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.profile}); final BelyProfile profile;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}
class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  @override
  Widget build(BuildContext context) => SafeArea(child: BlocBuilder<DiscoveryCubit, DiscoveryState>(builder: (context, state) {
    final filtered = state.salons.where((s) => '${s.name} ${s.category} ${s.city}'.toLowerCase().contains(_search.text.toLowerCase())).toList();
    return RefreshIndicator(onRefresh: () => context.read<DiscoveryCubit>().load(nearby: state.nearby), child: CustomScrollView(slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 8), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _BrandMark(), const SizedBox(height: 24), Text('Oi, ${widget.profile.name.split(' ').first} 👋', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 6), const Text('Seu próximo momento de cuidado está por aqui.'), const SizedBox(height: 20),
        TextField(controller: _search, onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Busque serviço, salão ou cidade')),
        const SizedBox(height: 12), Row(children: [Expanded(child: Text(state.nearby ? 'Salões perto de você' : 'Salões para conhecer', style: Theme.of(context).textTheme.titleLarge)), OutlinedButton.icon(onPressed: state.loading ? null : () => context.read<DiscoveryCubit>().load(nearby: !state.nearby), icon: const Icon(Icons.near_me_outlined, size: 18), label: Text(state.nearby ? 'Perto de mim' : 'Usar localização'))]),
        if (state.error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(state.error!, style: const TextStyle(color: BelyTheme.muted))),
      ]))),
      if (state.loading && state.salons.isEmpty) const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
      if (!state.loading && filtered.isEmpty) SliverFillRemaining(child: Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(state.error ?? 'Ainda não há salões por aqui. Volte em breve!', textAlign: TextAlign.center)))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), sliver: SliverList.separated(itemCount: filtered.length, separatorBuilder: (_, __) => const SizedBox(height: 14), itemBuilder: (context, index) => SalonCard(salon: filtered[index], onTap: () => _showSalon(context, filtered[index])))),
    ]));
  }));

  void _showSalon(BuildContext context, Salon salon) {
    final discovery = context.read<DiscoveryCubit>();
    final appointments = context.read<AppointmentsCubit>();
    showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, backgroundColor: Colors.transparent, builder: (_) => MultiBlocProvider(
      providers: [BlocProvider.value(value: discovery), BlocProvider.value(value: appointments)],
      child: _SalonDetail(salon: salon),
    ));
  }
}

class SalonCard extends StatelessWidget {
  const SalonCard({super.key, required this.salon, required this.onTap}); final Salon salon; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(22), onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), child: SizedBox(height: 154, width: double.infinity, child: _SalonImage(url: salon.imageUrl, category: salon.category))),
    Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 16), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(salon.name, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 4), Text('${salon.category} · ${salon.city}', style: Theme.of(context).textTheme.bodySmall)])), if (salon.distanceKm != null) Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: BelyTheme.lilac, borderRadius: BorderRadius.circular(30)), child: Text('${salon.distanceKm!.toStringAsFixed(1)} km', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BelyTheme.plum)))])),
  ])));
}

class _SalonImage extends StatelessWidget {
  const _SalonImage({required this.url, required this.category}); final String url, category;
  @override
  Widget build(BuildContext context) => url.isEmpty ? Container(color: BelyTheme.lilac, child: const Center(child: Icon(Icons.spa_outlined, size: 45, color: BelyTheme.plum))) : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: BelyTheme.lilac, child: const Center(child: Icon(Icons.storefront_outlined, size: 42, color: BelyTheme.plum))));
}

class _SalonDetail extends StatefulWidget {
  const _SalonDetail({required this.salon}); final Salon salon;
  @override
  State<_SalonDetail> createState() => _SalonDetailState();
}
class _SalonDetailState extends State<_SalonDetail> {
  SalonService? _selected;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscoveryCubit>();
    return Container(decoration: BoxDecoration(color: BelyTheme.cream, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))), child: DraggableScrollableSheet(expand: false, initialChildSize: .84, minChildSize: .6, maxChildSize: .96, builder: (context, scroll) => ListView(controller: scroll, padding: const EdgeInsets.fromLTRB(20, 12, 20, 30), children: [
      Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: BelyTheme.line, borderRadius: BorderRadius.circular(4)))), const SizedBox(height: 16),
      ClipRRect(borderRadius: BorderRadius.circular(22), child: SizedBox(height: 180, child: _SalonImage(url: widget.salon.imageUrl, category: widget.salon.category))), const SizedBox(height: 18),
      Text(widget.salon.name, style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 6), Text('${widget.salon.category} · ${widget.salon.city}', style: Theme.of(context).textTheme.bodyMedium), if (widget.salon.address.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(widget.salon.address, style: Theme.of(context).textTheme.bodySmall)),
      if (widget.salon.whatsappPhone.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: OutlinedButton.icon(onPressed: () => _openWhatsApp(widget.salon), icon: const Icon(Icons.chat_outlined), label: const Text('Conversar pelo WhatsApp'))),
      const SizedBox(height: 22), Text('Escolha um serviço', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8),
      FutureBuilder<List<SalonService>>(future: cubit.services(widget.salon.id), builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator()));
        if (snap.hasError) return Text('Não foi possível carregar os serviços.');
        final services = snap.data ?? [];
        if (services.isEmpty) return const Text('Este salão ainda não cadastrou serviços.');
        return Column(children: services.map((service) => Card(child: RadioListTile<SalonService>(value: service, groupValue: _selected, onChanged: (v) => setState(() => _selected = v), title: Text(service.name), subtitle: Text('${service.durationMinutes} min'), secondary: Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(service.price), style: const TextStyle(color: BelyTheme.plum, fontWeight: FontWeight.w700))))).toList());
      }),
      if (_selected != null) ...[
        const SizedBox(height: 14), Text('Horários disponíveis', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8),
        FutureBuilder<List<SalonSlot>>(key: ValueKey(_selected!.id), future: cubit.slots(widget.salon.id, _selected!.id), builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return const Text('Não foi possível carregar os horários.');
          final slots = snap.data ?? [];
          if (slots.isEmpty) return const Text('Sem horários livres no momento.');
          return Wrap(spacing: 8, runSpacing: 8, children: slots.map((slot) => OutlinedButton(onPressed: () async {
            try { await cubit.book(widget.salon, _selected!, slot); if (!context.mounted) return; await context.read<AppointmentsCubit>().load(); if (!context.mounted) return; Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pedido enviado! Você acompanha a confirmação na sua agenda.'))); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Esse horário acabou de ser reservado. Escolha outro.'))); }
          }, child: Text(DateFormat('EEE, dd/MM · HH:mm', 'pt_BR').format(slot.startsAt)))).toList());
        }),
      ],
    ])));
  }

  Future<void> _openWhatsApp(Salon salon) async {
    final phone = salon.whatsappPhone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.https('wa.me', '/$phone', {'text': 'Olá! Encontrei seu espaço no Bely e gostaria de saber mais sobre os serviços.'});
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key, required this.profile}); final BelyProfile profile;
  @override
  Widget build(BuildContext context) => SafeArea(child: BlocBuilder<AppointmentsCubit, AppointmentsState>(builder: (context, state) {
    final isSalon = profile.role == 'salon';
    final revenue = state.items.where((a) => a.status == 'completed').fold<double>(0, (sum, a) => sum + a.price);
    return RefreshIndicator(onRefresh: () => context.read<AppointmentsCubit>().load(), child: CustomScrollView(slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isSalon ? 'Agenda do salão' : 'Seus agendamentos', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 6), Text(isSalon ? 'Acompanhe pedidos e atendimentos confirmados.' : 'Todos os seus momentos de cuidado, em um só lugar.'), if (isSalon) ...[const SizedBox(height: 16), Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: BelyTheme.lilac, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Receita de atendimentos concluídos'), const SizedBox(height: 5), Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(revenue), style: Theme.of(context).textTheme.titleLarge)]))]]))),
      if (state.loading && state.items.isEmpty) const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
      if (!state.loading && state.items.isEmpty) const SliverFillRemaining(child: Center(child: Padding(padding: EdgeInsets.all(30), child: Text('Sua agenda ainda está vazia. Os agendamentos aparecerão aqui.', textAlign: TextAlign.center)))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), sliver: SliverList.separated(itemCount: state.items.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (context, i) => AppointmentCard(item: state.items[i], isSalon: isSalon))),
    ]));
  }));
}

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({super.key, required this.item, required this.isSalon}); final BelyAppointment item; final bool isSalon;
  @override
  Widget build(BuildContext context) {
    final statusLabels = {'requested': 'Aguardando confirmação', 'confirmed': 'Confirmado', 'rejected': 'Recusado', 'cancelled': 'Cancelado', 'completed': 'Concluído'};
    final canManage = isSalon && item.status == 'requested'; final canCancel = !isSalon && (item.status == 'requested' || item.status == 'confirmed');
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(isSalon ? item.clientName : item.salon, style: Theme.of(context).textTheme.titleMedium)), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: BelyTheme.lilac, borderRadius: BorderRadius.circular(20)), child: Text(statusLabels[item.status] ?? item.status, style: const TextStyle(fontSize: 11, color: BelyTheme.plum, fontWeight: FontWeight.w600)))]),
      const SizedBox(height: 7), Text(item.service), const SizedBox(height: 10), Row(children: [const Icon(Icons.calendar_today_outlined, size: 16, color: BelyTheme.muted), const SizedBox(width: 7), Text(DateFormat("dd/MM/yyyy 'às' HH:mm", 'pt_BR').format(item.startsAt)), const Spacer(), Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(item.price), style: const TextStyle(fontWeight: FontWeight.w700))]),
      if (item.status != 'cancelled' && item.status != 'rejected') TextButton.icon(onPressed: () => _addToCalendar(item), icon: const Icon(Icons.event_available_outlined, size: 18), label: const Text('Adicionar ao Google Calendar')),
      if (canManage || canCancel) ...[const SizedBox(height: 4), Wrap(spacing: 8, children: [if (canManage) OutlinedButton(onPressed: () => context.read<AppointmentsCubit>().setStatus(item.id, 'rejected'), child: const Text('Recusar')), if (canManage) FilledButton(onPressed: () => context.read<AppointmentsCubit>().setStatus(item.id, 'confirmed'), child: const Text('Confirmar')), if (isSalon && item.status == 'confirmed') FilledButton(onPressed: () => context.read<AppointmentsCubit>().setStatus(item.id, 'completed'), child: const Text('Concluir')), if (canCancel) TextButton(onPressed: () => context.read<AppointmentsCubit>().setStatus(item.id, 'cancelled'), child: const Text('Cancelar'))])],
    ])));
  }

  Future<void> _addToCalendar(BelyAppointment item) async {
    final start = item.startsAt.toUtc();
    final end = start.add(Duration(minutes: item.durationMinutes));
    String stamp(DateTime value) => DateFormat("yyyyMMdd'T'HHmmss'Z'").format(value);
    final uri = Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE', 'text': '${item.service} · ${item.salon}',
      'dates': '${stamp(start)}/${stamp(end)}', 'details': 'Agendamento organizado pelo Bely',
      'ctz': 'America/Sao_Paulo',
    });
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class SalonHome extends StatelessWidget {
  const SalonHome({super.key, required this.profile}); final BelyProfile profile;
  @override
  Widget build(BuildContext context) => SafeArea(child: BlocBuilder<SalonCubit, SalonState>(builder: (context, state) {
    if (state.loading && state.salon == null) return const Center(child: CircularProgressIndicator());
    if (state.salon == null) return _CreateSalon(onSave: (name, category, city, address, image, phone, lat, lon) => context.read<SalonCubit>().saveSalon(name: name, category: category, city: city, address: address, imageUrl: image, whatsappPhone: phone, latitude: lat, longitude: lon));
    final salon = state.salon!;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), children: [
      const _BrandMark(), const SizedBox(height: 24), Text('Seu espaço no Bely', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 6), const Text('Mantenha seu perfil e horários atualizados.'), const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [Container(width: 56, height: 56, decoration: BoxDecoration(color: BelyTheme.lilac, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.storefront_outlined, color: BelyTheme.plum)), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(salon['name'] as String, style: Theme.of(context).textTheme.titleMedium), Text('${salon['category']} · ${salon['city']}', style: Theme.of(context).textTheme.bodySmall)])), const Icon(Icons.check_circle, color: Colors.green)]))),
      Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => _editSalon(context, salon), icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Editar perfil do salão'))),
      const SizedBox(height: 22), Row(children: [Expanded(child: Text('Serviços', style: Theme.of(context).textTheme.titleLarge)), FilledButton.icon(onPressed: () => _serviceDialog(context), icon: const Icon(Icons.add, size: 18), label: const Text('Adicionar'))]), const SizedBox(height: 8),
      if (state.services.isEmpty) const Text('Adicione seus serviços para clientes poderem agendar.'),
      ...state.services.map((s) => Card(child: ListTile(title: Text(s.name), subtitle: Text('${s.durationMinutes} min'), trailing: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 0, children: [Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(s.price), style: const TextStyle(fontWeight: FontWeight.w700)), IconButton(tooltip: 'Editar serviço', onPressed: () => _serviceDialog(context, service: s), icon: const Icon(Icons.edit_outlined, size: 19)), IconButton(tooltip: 'Remover serviço', onPressed: () => context.read<SalonCubit>().removeService(s.id), icon: const Icon(Icons.delete_outline, size: 19))])))),
      if (state.services.isNotEmpty) ...[
        const SizedBox(height: 14), OutlinedButton.icon(onPressed: () => _slotDialog(context, state.services), icon: const Icon(Icons.add_alarm), label: const Text('Adicionar horário disponível')),
        const SizedBox(height: 18), Text('Horários disponíveis', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8),
        if (state.slots.isEmpty) const Text('Nenhum horário aberto no momento.'),
        ...state.slots.map((slot) => Card(child: ListTile(leading: const Icon(Icons.schedule, color: BelyTheme.plum), title: Text(DateFormat("EEE, dd/MM 'às' HH:mm", 'pt_BR').format(slot.startsAt)), trailing: IconButton(tooltip: 'Excluir horário', onPressed: () => context.read<SalonCubit>().deleteSlot(slot.id), icon: const Icon(Icons.delete_outline))))),
      ],
      const SizedBox(height: 18), const _InfoPanel(text: 'Pedidos de agendamento ficam na aba Agenda. Quando o atendimento acontecer, marque como concluído para atualizar sua receita no painel.'),
    ]);
  }));

  void _serviceDialog(BuildContext context, {SalonService? service}) {
    final name = TextEditingController(text: service?.name ?? '');
    final price = TextEditingController(text: service?.price.toStringAsFixed(2) ?? '');
    final mins = TextEditingController(text: service?.durationMinutes.toString() ?? '45');
    var saving = false;
    String? errorMessage;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(service == null ? 'Novo serviço' : 'Editar serviço'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome do serviço')),
              const SizedBox(height: 10),
              TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Preço (R\$)')),
              const SizedBox(height: 10),
              TextField(controller: mins, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Duração (minutos)')),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(errorMessage!, style: TextStyle(color: Theme.of(dialogContext).colorScheme.error)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Voltar'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final serviceName = name.text.trim();
                      final parsedPrice = double.tryParse(price.text.replaceAll(',', '.'));
                      final parsedMinutes = int.tryParse(mins.text);
                      if (serviceName.isEmpty || parsedPrice == null || parsedMinutes == null) {
                        setDialogState(() => errorMessage = 'Preencha nome, preço e duração com valores válidos.');
                        return;
                      }
                      if (parsedPrice < 0 || parsedMinutes < 5 || parsedMinutes > 600) {
                        setDialogState(() => errorMessage = 'O preço não pode ser negativo e a duração deve ser de 5 a 600 minutos.');
                        return;
                      }

                      setDialogState(() {
                        saving = true;
                        errorMessage = null;
                      });
                      try {
                        final cubit = context.read<SalonCubit>();
                        if (service == null) {
                          await cubit.addService(serviceName, parsedPrice, parsedMinutes);
                        } else {
                          await cubit.updateService(service.id, serviceName, parsedPrice, parsedMinutes);
                        }
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (error) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() {
                          saving = false;
                          errorMessage = 'Não foi possível salvar o serviço: $error';
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      name.dispose();
      price.dispose();
      mins.dispose();
    });
  }

  void _editSalon(BuildContext context, Map<String, dynamic> salon) {
    final name = TextEditingController(text: salon['name'] as String? ?? '');
    final category = TextEditingController(text: salon['category'] as String? ?? '');
    final city = TextEditingController(text: salon['city'] as String? ?? '');
    final address = TextEditingController(text: salon['address'] as String? ?? '');
    final image = TextEditingController(text: salon['image_url'] as String? ?? '');
    final phone = TextEditingController(text: salon['whatsapp_phone'] as String? ?? '');
    final lat = TextEditingController(text: salon['latitude']?.toString() ?? '');
    final lon = TextEditingController(text: salon['longitude']?.toString() ?? '');
    showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Editar salão'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome')), TextField(controller: category, decoration: const InputDecoration(labelText: 'Especialidade')), TextField(controller: city, decoration: const InputDecoration(labelText: 'Cidade')), TextField(controller: address, decoration: const InputDecoration(labelText: 'Endereço')), TextField(controller: image, decoration: const InputDecoration(labelText: 'URL da foto')), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'WhatsApp com código do país')), TextField(controller: lat, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Latitude')), TextField(controller: lon, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Longitude'))])), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')), FilledButton(onPressed: () async { await context.read<SalonCubit>().saveSalon(id: salon['id'].toString(), name: name.text.trim(), category: category.text.trim(), city: city.text.trim(), address: address.text.trim(), imageUrl: image.text.trim(), whatsappPhone: phone.text.trim(), latitude: double.tryParse(lat.text.replaceAll(',', '.')), longitude: double.tryParse(lon.text.replaceAll(',', '.'))); if (dialogContext.mounted) Navigator.pop(dialogContext); }, child: const Text('Salvar'))]));
  }

  void _slotDialog(BuildContext context, List<SalonService> services) {
    SalonService selected = services.first; DateTime? date; TimeOfDay time = TimeOfDay.now();
    showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (dialogBuildContext, setState) => AlertDialog(title: const Text('Novo horário'), content: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField<SalonService>(value: selected, items: services.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(), onChanged: (v) => setState(() => selected = v ?? selected)), const SizedBox(height: 10), OutlinedButton.icon(onPressed: () async { final d = await showDatePicker(context: dialogBuildContext, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)), initialDate: DateTime.now()); if (d != null) setState(() => date = d); }, icon: const Icon(Icons.calendar_month), label: Text(date == null ? 'Escolher data' : DateFormat('dd/MM/yyyy').format(date!))), OutlinedButton.icon(onPressed: () async { final t = await showTimePicker(context: dialogBuildContext, initialTime: time); if (t != null) setState(() => time = t); }, icon: const Icon(Icons.schedule), label: Text(time.format(dialogBuildContext)))]), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Voltar')), FilledButton(onPressed: date == null ? null : () async { final at = DateTime(date!.year, date!.month, date!.day, time.hour, time.minute); try { await context.read<SalonCubit>().addSlot(selected.id, at); if (!dialogContext.mounted) return; Navigator.pop(dialogContext); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Horário adicionado.'))); } catch (_) { if (dialogContext.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível adicionar esse horário. Confira se a data ainda está no futuro.'))); } }, child: const Text('Salvar'))])));
  }
}

class _CreateSalon extends StatefulWidget {
  const _CreateSalon({required this.onSave}); final void Function(String, String, String, String, String, String, double?, double?) onSave;
  @override
  State<_CreateSalon> createState() => _CreateSalonState();
}
class _CreateSalonState extends State<_CreateSalon> {
  final _name = TextEditingController(), _category = TextEditingController(), _city = TextEditingController(), _address = TextEditingController(), _image = TextEditingController(), _phone = TextEditingController(), _lat = TextEditingController(), _lon = TextEditingController();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [const _BrandMark(), const SizedBox(height: 30), Text('Apresente seu espaço', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 8), const Text('Preencha o perfil para clientes encontrarem seu salão.'), const SizedBox(height: 20),
    TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nome do salão')), const SizedBox(height: 10), TextField(controller: _category, decoration: const InputDecoration(labelText: 'Especialidade · ex.: cabelo, unhas')), const SizedBox(height: 10), TextField(controller: _city, decoration: const InputDecoration(labelText: 'Cidade')), const SizedBox(height: 10), TextField(controller: _address, decoration: const InputDecoration(labelText: 'Endereço')), const SizedBox(height: 10), TextField(controller: _image, decoration: const InputDecoration(labelText: 'URL de uma foto (opcional)')), const SizedBox(height: 10), TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'WhatsApp com código do país (opcional)')), const SizedBox(height: 10), TextField(controller: _lat, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Latitude (para aparecer por proximidade)')), const SizedBox(height: 10), TextField(controller: _lon, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Longitude')), const SizedBox(height: 16),
    FilledButton(onPressed: () { if (_name.text.trim().isEmpty || _city.text.trim().isEmpty) return; widget.onSave(_name.text.trim(), _category.text.trim().isEmpty ? 'Beleza' : _category.text.trim(), _city.text.trim(), _address.text.trim(), _image.text.trim(), _phone.text.trim(), double.tryParse(_lat.text.replaceAll(',', '.')), double.tryParse(_lon.text.replaceAll(',', '.'))); }, child: const Text('Publicar meu salão'))]);
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.profile}); final BelyProfile profile;
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.all(22), children: [const _BrandMark(), const SizedBox(height: 28), Text('Seu perfil', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 14), Card(child: ListTile(leading: const CircleAvatar(backgroundColor: BelyTheme.lilac, child: Icon(Icons.person_outline, color: BelyTheme.plum)), title: Text(profile.name), subtitle: Text(profile.role == 'salon' ? 'Salão / profissional' : 'Cliente'))), const SizedBox(height: 18), const _InfoPanel(text: 'No Bely, você encontra profissionais por localização, consulta serviços e acompanha seus agendamentos em um só lugar.'), const SizedBox(height: 20), OutlinedButton.icon(onPressed: () => context.read<AuthCubit>().logout(), icon: const Icon(Icons.logout), label: const Text('Sair da conta'))]));
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => const Text('bely.', style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.w800, fontSize: 34, letterSpacing: -2, color: BelyTheme.plum));
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.text}); final String text;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: BelyTheme.lilac.withOpacity(.72), borderRadius: BorderRadius.circular(18)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.lightbulb_outline, color: BelyTheme.plum), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(height: 1.4)))]));
}
