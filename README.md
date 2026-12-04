# Bely · app Flutter

MVP mobile para aproximar clientes de salões e profissionais. O fluxo implementado cobre descoberta por localização, perfil do salão, serviços, horários, pedido e gestão de agendamento, além do resumo de receita dos atendimentos concluídos.

## O que está no projeto

- Cadastro e login por e-mail com Supabase Auth; o perfil distingue cliente e salão.
- Catálogo online de salões e serviços, com imagem, cidade e endereço.
- Busca por texto e ordenação por distância usando a localização do aparelho.
- Agendamento atômico: o banco reserva o horário e evita duas reservas para a mesma vaga.
- Agenda por usuário, confirmação/recusa pelo salão, cancelamento pelo cliente e conclusão do atendimento.
- Atalho para criar um evento no Google Calendar e contato opcional do salão pelo WhatsApp.
- Painel do salão com edição do perfil e dos serviços, criação/remoção de horários e receita concluída.
- Dados persistidos no PostgreSQL do Supabase, protegidos por políticas RLS.

## Preparar no computador

O workspace recebeu o código Dart, mas não tem o Flutter SDK instalado para gerar os diretórios nativos nem executar o app. Com Flutter instalado:

1. Abra um projeto Supabase novo para o Bely. Não use o banco Beauty Maybe, que pertence a outro produto.
2. No Supabase, abra **SQL Editor** e execute `supabase/schema.sql` uma vez.
3. Na configuração de Auth, defina se o cadastro exige confirmação de e-mail. Se exigir, a pessoa confirma o e-mail e depois entra; o app solicita o perfil na primeira sessão.
4. Gere os diretórios de plataforma dentro desta pasta e instale dependências:

   ```bash
   flutter create . --platforms=android,ios,web
   flutter pub get
   ```

5. Para Android, adicione ao `android/app/src/main/AndroidManifest.xml`, antes da tag `<application>`:

   ```xml
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   ```

   Para iOS, adicione em `ios/Runner/Info.plist`:

   ```xml
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>Usamos sua localização para mostrar salões próximos.</string>
   ```

6. Inicie com a URL e a chave pública (publishable/anon) do projeto Supabase:

   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
   ```

   Nunca coloque uma `service_role` ou secret key no app.

## Camadas exigidas no trabalho

| Camada | Código | Responsabilidade |
| --- | --- | --- |
| Interface gráfica | `lib/src/ui/` | Telas, navegação, formulários e apresentação dos registros |
| Bloc | `lib/src/logic/bely_cubits.dart` | Estado e ações de autenticação, descoberta, salão e agenda |
| Data Provider | `lib/src/data/bely_repository.dart` | Chamadas de Auth, consultas e gravações no Supabase |

O app usa `Cubit` do `flutter_bloc`, que faz parte do padrão Bloc. A interface não acessa o banco diretamente: encaminha ações ao Cubit, que usa o repositório.

## Apresentação do trabalho

1. Mostre cadastro e login e explique que Supabase Auth valida a conta (sem senha fixa no código).
2. Entre como cliente: busque um salão, permita localização, escolha serviço e horário e envie o agendamento.
3. Mostre o novo registro na tabela `appointments` no Supabase e como `create_booking` marca o horário como ocupado.
4. Entre com uma conta de salão: cadastre perfil, serviço e horário; confirme um pedido e conclua o atendimento.
5. Mostre `appointments`, `services`, `available_slots` e o resumo de receita. As políticas RLS limitam cada usuário aos dados que pode alterar.
6. Explique o atalho de calendário e mostre o código separado em interface, Cubit e Data Provider.

## Escolhas técnicas

- `supabase_flutter` fica fixado na linha estável 2.18.3 para manter a API v2 do exemplo previsível; o pacote v3 muda APIs e ainda está em rollout. A atualização para v3 deve ser feita com o guia de migração oficial.
- O app requer internet para autenticação e para carregar/gravar salões, serviços, horários e agendamentos.
- Os salões precisam ser cadastrados por contas do tipo salão antes de aparecerem na busca. Inclua URLs públicas de imagens para que a lista mostre fotos relevantes.
- A busca por proximidade usa o GPS do cliente e as coordenadas do salão, preenchidas no cadastro/edição do salão. Salões sem coordenadas continuam na lista, mas aparecem depois dos que têm localização.
- Para o link do WhatsApp funcionar, o salão informa o número com código do país (por exemplo, `5511999999999`).
- Os pedidos não fazem cobrança. A receita soma os atendimentos que o salão marcou como concluídos.

## Estrutura

```text
lib/
  main.dart
  src/
    app.dart
    models.dart
    data/bely_repository.dart
    logic/bely_cubits.dart
    ui/screens.dart
    ui/theme.dart
supabase/schema.sql
```
