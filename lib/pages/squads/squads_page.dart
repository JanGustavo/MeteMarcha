import '../account/account_gate.dart';
import '../consistency/cloud_rewards_card.dart';
import '../../core/media/photo_capture.dart';
import '../../core/media/video_cover.dart';
import '../../core/services/story_audio_controller.dart';
import '../../core/media/social_video_card.dart';
import '../../core/media/social_video.dart';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import '../../core/services/squad_invite_service.dart';
import 'dart:async';
import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'squad_editor.dart';
import 'workout_report.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../core/services/account_service.dart';
import '../../core/services/squad_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design_components.dart';

class SquadsPage extends StatefulWidget {
  const SquadsPage({super.key});
  @override
  State<SquadsPage> createState() => _SquadsPageState();
}

class _SquadsPageState extends State<SquadsPage> {
  final api = SquadService();
  Map<String, dynamic>? group;
  List<dynamic> groups = [], members = [], stories = [];
  Map<String, String> headers = {};
  String? error, cursor;
  bool loading = true, busy = false, canEdit = false, unauthenticated = false;
  @override
  void initState() {
    super.initState();
    SquadInviteService.pending.addListener(inviteReceived);
    load().then((_) => inviteReceived());
  }

  bool inviteOpen = false;
  @override
  void dispose() {
    SquadInviteService.pending.removeListener(inviteReceived);
    super.dispose();
  }

  void inviteReceived() {
    if (SquadInviteService.pending.value == null || inviteOpen || !mounted)
      return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || inviteOpen) return;
      final code = SquadInviteService.pending.value;
      if (code == null) return;
      inviteOpen = true;
      final accepted = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
                  title: const Text('Convite para um squad'),
                  content: const Text(
                      'Quer entrar no squad deste convite? Ele passará a ser o seu squad ativo.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Agora não')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Entrar no squad'))
                  ]));
      if (accepted == true && mounted)
        await action(() async {
          await api.request('POST', '/v1/groups/join', {'code': code});
          await SquadInviteService.clear();
          await load();
        });
      if (accepted == false) await SquadInviteService.clear();
      inviteOpen = false;
    });
  }

  void message(Object e) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
  }

  String _initial(String? text) {
    final trimmed = (text ?? '').trim();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  Color _groupColor(Map<String, dynamic>? g) {
    final raw = (g?['color'] as String?) ?? '';
    if (raw.length == 7 && raw.startsWith('#')) {
      final parsed = int.tryParse(raw.substring(1), radix: 16);
      if (parsed != null) return Color(parsed | 0xff000000);
    }
    return AppColors.primaryLight;
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
      unauthenticated = false;
    });
    try {
      headers = await api.headers();
      final listResult = await api.request('GET', '/v1/groups');
      groups = listResult['groups'] ?? [];
      final result = await api.request('GET', '/v1/groups/me');
      group = result['group'];
      canEdit = result['can_edit'] == true;
      members = result['members'] ?? [];
      final feed = await api.request('GET', '/v1/feed');
      stories = feed['stories'];
      cursor = feed['next_cursor'];
    } on AccountException catch (e) {
      if (e.code == 'not_in_group') {
        group = null;
        groups = [];
        stories = [];
      } else {
        unauthenticated = e.code == 'unauthorized' ||
            e.message.contains('Entre na sua conta');
        error = e.message;
      }
    } catch (_) {
      error = 'Não foi possível carregar os squads. Tente novamente.';
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> switchSquad(String groupId) => action(() async {
        await api.request('PUT', '/v1/groups/active', {'group_id': groupId});
        await load();
      });

  Future<void> showSquadSwitcher() async {
    await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Meus squads',
                          style:
                              Theme.of(sheetContext).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      for (final g in groups)
                        ListTile(
                            leading: CircleAvatar(
                                backgroundColor:
                                    _groupColor(Map<String, dynamic>.from(g)),
                                backgroundImage: (g['avatar'] ?? '').isEmpty
                                    ? null
                                    : MemoryImage(base64Decode(g['avatar'])),
                                child: (g['avatar'] ?? '').isEmpty
                                    ? Text(_initial(g['name']),
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: _onGroupColor(_groupColor(
                                                Map<String, dynamic>.from(g)))))
                                    : null),
                            title: Text(g['name']),
                            trailing: g['id'] == group?['id']
                                ? const Icon(Icons.check_circle)
                                : null,
                            onTap: () {
                              Navigator.pop(sheetContext);
                              if (g['id'] != group?['id']) {
                                switchSquad(g['id']);
                              }
                            }),
                      const Divider(),
                      ListTile(
                          leading: const Icon(Icons.add_circle_outline),
                          title: const Text('Criar novo squad'),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            enter(true);
                          }),
                      ListTile(
                          leading: const Icon(Icons.group_add_outlined),
                          title: const Text('Entrar com convite'),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            enter(false);
                          }),
                    ]))));
  }

  Future<void> action(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      message(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> enter(bool create) async {
    if (create) {
      final style = await Navigator.push<Map<String, dynamic>>(
          context, MaterialPageRoute(builder: (_) => const SquadEditor()));
      if (style == null) return;
      await action(() async {
        await api.request('POST', '/v1/groups', {'name': style['name']});
        try {
          await api.request('PATCH', '/v1/groups/me', style);
        } finally {
          await load();
        }
      });
      return;
    }
    final controller = TextEditingController();
    final value = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Entrar por convite'),
              content: TextField(
                  controller: controller,
                  maxLength: 300,
                  decoration:
                      const InputDecoration(labelText: 'Código do convite')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () {
                      if (controller.text.trim().isNotEmpty)
                        Navigator.pop(context, controller.text.trim());
                    },
                    child: const Text('Continuar'))
              ],
            ));
    if (value == null) return;
    await action(() async {
      await api.request('POST', '/v1/groups/join',
          {'code': Uri.tryParse(value)?.queryParameters['code'] ?? value});
      await load();
    });
  }

  Future<void> invite() => action(() async {
        final result = await api.request('POST', '/v1/groups/me/invites');
        if (!mounted) return;
        final code = result['invite']['code'];
        await SharePlus.instance.share(ShareParams(
            text:
                'Bora treinar com a gente no ${group!['name']}! \n${api.url('/invite').replace(queryParameters: {
                  'code': code
                })}\nToque no link para entrar no squad pelo Mete Marcha.\nSe precisar, entre por Squads → Tenho um convite e cole o código: $code\nO convite tem prazo e vale para uma pessoa.',
            subject: 'Convite para ${group!['name']}'));
      });
  Future<void> compose() async {
    final posted = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => StoryComposer(api: api)));
    if (posted == true) await load();
  }

  // ── Ajudantes do cabeçalho/feed ────────────────────────────────────

  /// Texto legível sobre a cor do squad (dado do usuário): escolhe entre
  /// branco quente e grafite pelo contraste WCAG contra o fundo.
  Color _onGroupColor(Color bg) {
    double ratio(Color a, Color b) {
      final l1 = a.computeLuminance(), l2 = b.computeLuminance();
      final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
      return (hi + 0.05) / (lo + 0.05);
    }

    return ratio(bg, AppColors.warmWhite) >= ratio(bg, AppColors.graphite)
        ? AppColors.warmWhite
        : AppColors.graphite;
  }

  void _openAuthorStories(String authorId) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => StoryViewer(
                api: api,
                stories: stories
                    .where((s) => s['author']['id'] == authorId)
                    .toList(),
                headers: headers,
                onDeleted: load)));
  }

  Future<void> _showMembersSheet() => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: .5,
          minChildSize: .3,
          maxChildSize: .9,
          builder: (context, controller) => ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text('Quem treina junto',
                        style: Theme.of(context).textTheme.headlineSmall),
                    for (final m in members)
                      ListTile(
                          onTap: () => showMemberShowcase(
                              context, api, m['user_id'], m['display_name']),
                          leading: CircleAvatar(
                              child: Text(_initial(m['display_name']))),
                          title: Text(m['display_name']),
                          subtitle: Text(m['role'] == 'owner'
                              ? 'Administrador'
                              : 'Membro'))
                  ])));

  Future<void> _editSquad() async {
    final style = await Navigator.push<Map<String, dynamic>>(
        context, MaterialPageRoute(builder: (_) => SquadEditor(group: group)));
    if (style != null)
      await action(() async {
        await api.request('PATCH', '/v1/groups/me', style);
        await load();
      });
  }

  Future<void> _leaveSquad() async {
    final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Sair do squad?'),
                content: const Text(
                    'Você perderá o acesso às publicações deste squad.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar')),
                  TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Sair'))
                ]));
    if (leave == true)
      await action(() async {
        await api.request('POST', '/v1/groups/me/leave');
        await load();
      });
  }

  /// Cabeçalho compacto: avatar com anel na cor do squad, nome, metadado em
  /// mono e ações (trocar, menu com personalizar/convidar/membros/sair).
  Widget _buildSquadHeader(BuildContext context) {
    final squadColor = _groupColor(group);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: squadColor, width: 2.5),
          ),
          child: CircleAvatar(
              radius: 24,
              backgroundColor: squadColor,
              backgroundImage: (group!['avatar'] ?? '').isEmpty
                  ? null
                  : MemoryImage(base64Decode(group!['avatar'])),
              child: (group!['avatar'] ?? '').isEmpty
                  ? Text(_initial(group!['name']),
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: _onGroupColor(squadColor)))
                  : null),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            onTap: busy ? null : _showMembersSheet,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(group!['name'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                      '${members.length} DE ${group!['max_members'] ?? 10} MEMBROS',
                      style: AppTextStyles.descriptor(context.onSurface)),
                ],
              ),
            ),
          ),
        ),
        IconButton(
            onPressed: busy ? null : showSquadSwitcher,
            tooltip: 'Trocar ou adicionar squad',
            icon: const Icon(Icons.swap_horiz)),
        PopupMenuButton<String>(
          tooltip: 'Opções do squad',
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _editSquad();
              case 'invite':
                invite();
              case 'members':
                _showMembersSheet();
              case 'leave':
                _leaveSquad();
            }
          },
          itemBuilder: (context) => [
            if (canEdit)
              const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Personalizar squad'))),
            const PopupMenuItem(
                value: 'invite',
                child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.person_add_outlined),
                    title: Text('Convidar pessoas'))),
            const PopupMenuItem(
                value: 'members',
                child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.people_outline),
                    title: Text('Ver membros'))),
            PopupMenuItem(
                value: 'leave',
                child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.logout, color: context.error),
                    title: Text('Sair do squad',
                        style: TextStyle(color: context.error)))),
          ],
        ),
      ]),
    );
  }

  /// Trilho de stories: "Seu story" primeiro, depois quem postou em 24h.
  /// Sem flag de visto no backend hoje: anel de acento para os demais e
  /// neutro para os próprios stories (lacuna registrada).
  Widget _buildStoriesRail(BuildContext context) {
    final authorIds = stories.map((s) => s['author']['id']).toSet().toList();
    Widget railItem({
      required String label,
      required Widget avatar,
      required VoidCallback? onTap,
    }) =>
        SizedBox(
          width: 72,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.md),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: [
                avatar,
                const SizedBox(height: 6),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.onBackground)),
              ]),
            ),
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text('STORIES · 24H',
            style: AppTextStyles.descriptor(context.onSurface)),
      ),
      SizedBox(
        height: 104,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            railItem(
              label: 'Seu story',
              onTap: busy ? null : compose,
              avatar: Stack(clipBehavior: Clip.none, children: [
                CircleAvatar(
                    radius: 28,
                    backgroundColor: context.surfaceColor,
                    child: Icon(Icons.photo_camera_outlined,
                        color: context.accent, size: 24)),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.add,
                        size: 14, color: AppColors.onPrimary),
                  ),
                ),
              ]),
            ),
            for (final id in authorIds)
              Builder(builder: (context) {
                final first =
                    stories.firstWhere((s) => s['author']['id'] == id);
                final mine = stories
                    .where((s) => s['author']['id'] == id)
                    .every((s) => s['mine'] == true);
                final name = first['author']['display_name'] as String;
                return railItem(
                  label: mine ? 'Você' : name.split(' ').first,
                  onTap: () => _openAuthorStories(id),
                  avatar: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: mine ? context.divider : context.accent,
                          width: 2.5),
                    ),
                    child: CircleAvatar(
                        radius: 26,
                        backgroundColor: context.surfaceColor,
                        child: Text(_initial(name),
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: context.onBackground))),
                  ),
                );
              }),
          ],
        ),
      ),
      if (stories.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
              'Nenhum story nas últimas 24 horas. Poste o primeiro treino.',
              style: TextStyle(fontSize: 12, color: context.onSurface)),
        ),
    ]);
  }

  Widget _buildFeedEmpty(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.fitness_center_rounded,
                  size: 32, color: context.onSurface),
              const SizedBox(height: 12),
              const Text('Nenhum treino compartilhado ainda',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Compartilhe seu treino para o squad acompanhar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: context.onSurface)),
              const SizedBox(height: 16),
              FilledButton.icon(
                  onPressed: busy ? null : compose,
                  icon: const Icon(Icons.add_a_photo_outlined, size: 20),
                  label: const Text('Compartilhar treino')),
              if (members.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Text('QUEM TREINA JUNTO',
                    style: AppTextStyles.descriptor(context.onSurface)),
                const SizedBox(height: 8),
                for (final m in members.take(6))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: CircleAvatar(
                        backgroundColor: context.surfaceColor,
                        child: Text(_initial(m['display_name']),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: context.onBackground))),
                    title: Text(m['display_name'],
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle:
                        Text(m['role'] == 'owner' ? 'Administrador' : 'Membro'),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                    onPressed: busy ? null : invite,
                    icon: const Icon(Icons.person_add_outlined, size: 20),
                    label: const Text('Convidar pessoas')),
              ],
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Squads'), actions: [
          IconButton(
              onPressed: loading ? null : load,
              tooltip: 'Atualizar',
              icon: const Icon(Icons.refresh))
        ]),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(error!, textAlign: TextAlign.center)),
                    if (unauthenticated) ...[
                      FilledButton(
                          onPressed: () =>
                              Navigator.of(context, rootNavigator: true)
                                  .pushAndRemoveUntil(
                                      MaterialPageRoute(
                                          builder: (_) => const AccountGate()),
                                      (_) => false),
                          child: const Text('Entrar ou criar conta')),
                      const SizedBox(height: 8),
                    ],
                    TextButton(
                        onPressed: load, child: const Text('Tentar novamente'))
                  ]))
                : group == null
                    ? Center(
                        child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CartadaBrandMark(height: 44),
                                  const SizedBox(height: 16),
                                  const Text('Seu treino, em boa companhia.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 12),
                                  Text(
                                      'Crie um squad de até dez pessoas ou entre com um convite.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: context.onSurface)),
                                  const SizedBox(height: 24),
                                  FilledButton(
                                      onPressed:
                                          busy ? null : () => enter(true),
                                      child: const Text('Criar squad')),
                                  TextButton(
                                      onPressed:
                                          busy ? null : () => enter(false),
                                      child: const Text('Tenho um convite'))
                                ])))
                    : RefreshIndicator(
                        onRefresh: load,
                        child: ListView(
                            padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
                            children: [
                              _buildSquadHeader(context),
                              _buildStoriesRail(context),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 8),
                                child: Text('FEED DO SQUAD',
                                    style: AppTextStyles.descriptor(
                                        context.onSurface)),
                              ),
                              if (stories.isEmpty) _buildFeedEmpty(context),
                              for (final story in stories)
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                  child: _StoryCard(
                                      key: ValueKey(story['id']),
                                      api: api,
                                      story: story,
                                      headers: headers,
                                      onDeleted: load),
                                ),
                              if (cursor != null)
                                TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => action(() async {
                                              final result = await api.request(
                                                  'GET',
                                                  '/v1/feed?before=$cursor');
                                              if (mounted)
                                                setState(() {
                                                  stories.addAll(
                                                      result['stories']);
                                                  cursor =
                                                      result['next_cursor'];
                                                });
                                            }),
                                    child: const Text('Carregar mais')),
                            ])),
      );
}

/// Tempo relativo de um story a partir de created_at (fallback: expirado -24h).
String _storyRelativeTime(dynamic story) {
  DateTime? at;
  final created = story['created_at'];
  if (created is String) at = DateTime.tryParse(created);
  at ??= DateTime.tryParse(story['visible_until']?.toString() ?? '')
      ?.subtract(const Duration(hours: 24));
  if (at == null) return '';
  final diff = DateTime.now().difference(at.toLocal());
  if (diff.isNegative || diff.inMinutes < 1) return 'agora';
  if (diff.inMinutes < 60) return 'há ${diff.inMinutes}min';
  if (diff.inHours < 24) return 'há ${diff.inHours}h';
  return 'há ${diff.inDays}d';
}

class _StoryPhoto extends StatefulWidget {
  const _StoryPhoto({
    required this.api,
    required this.path,
    required this.headers,
  });

  final SquadService api;
  final String path;
  final Map<String, String> headers;

  @override
  State<_StoryPhoto> createState() => _StoryPhotoState();
}

class _StoryPhotoState extends State<_StoryPhoto> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) =>
      Image.network(widget.api.url(widget.path).toString(),
          key: ValueKey(_attempt),
          headers: widget.headers,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, __, ___) => Center(
              child: TextButton.icon(
                  onPressed: () => setState(() => _attempt++),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar carregar a foto'))));
}

class _StoryCard extends StatefulWidget {
  const _StoryCard(
      {super.key,
      required this.api,
      required this.story,
      required this.headers,
      this.active = false,
      this.onDeleted});
  final SquadService api;
  final dynamic story;
  final bool active;
  final Map<String, String> headers;
  final VoidCallback? onDeleted;
  @override
  State<_StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<_StoryCard> {
  StoryAudioController? audio;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    if (widget.active)
      WidgetsBinding.instance.addPostFrameCallback((_) => startMusic());
  }

  @override
  void didUpdateWidget(covariant _StoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) {
      audio?.stop();
    } else if (!oldWidget.active) {
      startMusic();
    }
  }

  Future<void> startMusic() async {
    final track = widget.story['track'];
    if (track == null || !mounted) return;
    audio ??= StoryAudioController(
        loadBytes: () async {
          final response = await widget.api.client
              .get(widget.api.url(track['audio_url']), headers: widget.headers)
              .timeout(const Duration(seconds: 90));
          if (response.statusCode != 200) throw Exception('audio');
          return response.bodyBytes;
        },
        start: Duration(milliseconds: track['start_ms']),
        duration: Duration(milliseconds: track['duration_ms']));
    if (mounted) setState(() {});
    await audio!.activate();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    audio?.dispose();
    super.dispose();
  }

  Future<void> openViewer() async {
    await audio?.stop();
    if (!mounted) return;
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => StoryViewer(
                api: widget.api,
                stories: [widget.story],
                headers: widget.headers,
                onDeleted: widget.onDeleted)));
  }

  Future<void> confirmDelete() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Apagar story?'),
                content: const Text(
                    'Esta publicação será removida do squad para todos os membros.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Apagar'))
                ]));
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await widget.api.request('DELETE', '/v1/stories/${widget.story['id']}');
      widget.onDeleted?.call();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openReport() async {
    await audio?.stop();
    if (!mounted) return;
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => WorkoutReportPage(
                report: Map<String, dynamic>.from(
                    widget.story['workout_report']))));
    if (mounted && widget.active) await startMusic();
  }

  Future<void> react(String kind) async {
    setState(() => busy = true);
    try {
      final mine = widget.story['reactions']['mine'];
      final result = await widget.api.request(
          mine == kind ? 'DELETE' : 'PUT',
          '/v1/stories/${widget.story['id']}/reaction',
          mine == kind ? null : {'kind': kind});
      if (mounted)
        setState(() => widget.story['reactions'] = result['reactions']);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    final report = s['workout_report'] as Map<String, dynamic>?;
    String? summary;
    if (report != null && report['sets'] is List) {
      final sets = (report['sets'] as List).cast<dynamic>();
      final done = sets.where((e) => e['completed'] == true).toList();
      final exercises = done.map((e) => e['exercise']).toSet().length;
      summary =
          '$exercises exercícios · ${done.length} execuções · ${reportDuration(report['duration_seconds'] ?? 0)}';
    }
    final authorName = s['author']['display_name'] as String;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
                radius: 20,
                backgroundColor: context.surfaceColor,
                child: Text(
                    authorName.isEmpty
                        ? '?'
                        : String.fromCharCode(authorName.runes.first)
                            .toUpperCase(),
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: context.onBackground))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(_storyRelativeTime(s),
                        style: AppTextStyles.mono(
                            fontSize: 11, color: context.onSurface)),
                  ]),
            ),
            if (s['mine'] == true)
              IconButton(
                  tooltip: 'Apagar story',
                  onPressed: busy ? null : confirmDelete,
                  icon: const Icon(Icons.delete_outline))
          ]),
          if (report != null) ...[
            const SizedBox(height: 10),
            if (report['title'] is String &&
                (report['title'] as String).isNotEmpty)
              Text(report['title'] as String,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            if (summary != null) ...[
              const SizedBox(height: 4),
              Text(summary.toUpperCase(),
                  style: AppTextStyles.descriptor(context.onSurface)),
            ],
          ],
          const SizedBox(height: 10),
          if (s['video_url'] != null && s['video_url'] != '')
            SocialVideoCard(
                url: s['video_url'],
                active: widget.active,
                beforePlay: () => audio?.stop() ?? Future.value())
          else
            InkWell(
                onTap: report == null
                    ? (widget.active ? null : openViewer)
                    : openReport,
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    child: AspectRatio(
                        aspectRatio: 1,
                        child: _StoryPhoto(
                            api: widget.api,
                            path: s['photo_url'],
                            headers: widget.headers)))),
          if (report != null)
            TextButton.icon(
                onPressed: openReport,
                icon: const Icon(Icons.description_outlined),
                label: const Text('Ver treino completo')),
          if ((s['caption'] as String).isNotEmpty)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(s['caption'])),
          if (s['track'] != null)
            ListenableBuilder(
                listenable: audio ?? const AlwaysStoppedAnimation(0),
                builder: (context, _) => Column(children: [
                      Row(children: [
                        IconButton(
                            tooltip:
                                (audio?.muted == true || audio?.volume == 0)
                                    ? 'Ativar som'
                                    : 'Silenciar',
                            onPressed: () async {
                              if (!widget.active) {
                                await openViewer();
                                return;
                              }
                              if (audio == null)
                                await startMusic();
                              else
                                await audio!.toggleMute();
                              if (mounted) setState(() {});
                            },
                            icon: Icon(
                                (audio?.muted == true || audio?.volume == 0)
                                    ? Icons.volume_off
                                    : Icons.volume_up)),
                        Expanded(
                            child: Text(
                                '${s['track']['title']} · ${s['track']['artist']}')),
                        IconButton(
                            tooltip: 'Reproduzir música',
                            onPressed: widget.active ? startMusic : openViewer,
                            icon: Icon(audio?.loading == true
                                ? Icons.hourglass_top
                                : Icons.replay))
                      ]),
                      if (audio != null)
                        Slider(
                            value: audio!.volume,
                            label: '${(audio!.volume * 100).round()}%',
                            onChanged: audio!.setVolume),
                      if (audio?.error != null) Text(audio!.error!)
                    ])),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final entry in {
              'fire': '🔥',
              'muscle': '💪',
              'clap': '👏',
              'heart': '❤️'
            }.entries)
              FilterChip(
                  selected: s['reactions']['mine'] == entry.key,
                  onSelected: busy ? null : (_) => react(entry.key),
                  label: Text(
                      '${entry.value} ${s['reactions']['counts'][entry.key] ?? 0}'))
          ]),
        ]),
      ),
    );
  }
}

class StoryViewer extends StatefulWidget {
  const StoryViewer(
      {super.key,
      required this.api,
      required this.stories,
      required this.headers,
      this.onDeleted});
  final SquadService api;
  final List<dynamic> stories;
  final Map<String, String> headers;
  final VoidCallback? onDeleted;
  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> {
  final controller = PageController();
  late final List<dynamic> stories = List<dynamic>.from(widget.stories);
  int index = 0;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar:
          AppBar(title: Text('Publicação ${index + 1} de ${stories.length}')),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              IconButton(
                  tooltip: 'Publicação anterior',
                  onPressed: index == 0
                      ? null
                      : () => controller.previousPage(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut),
                  icon: const Icon(Icons.chevron_left)),
              Expanded(
                  child: LinearProgressIndicator(
                      value:
                          stories.isEmpty ? 0 : (index + 1) / stories.length)),
              IconButton(
                  tooltip: 'Próxima publicação',
                  onPressed: index + 1 >= stories.length
                      ? null
                      : () => controller.nextPage(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut),
                  icon: const Icon(Icons.chevron_right)),
            ])),
        Expanded(
            child: PageView.builder(
                controller: controller,
                itemCount: stories.length,
                onPageChanged: (value) => setState(() => index = value),
                itemBuilder: (context, i) => SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _StoryCard(
                        key: ValueKey(stories[i]['id']),
                        active: i == index,
                        api: widget.api,
                        story: stories[i],
                        headers: widget.headers,
                        onDeleted: () {
                          widget.onDeleted?.call();
                          if (stories.length <= 1) {
                            if (mounted) Navigator.pop(context);
                            return;
                          }
                          setState(() {
                            stories.removeAt(i);
                            if (index >= stories.length) {
                              index = stories.length - 1;
                            }
                          });
                        })))),
      ]));
}

class StoryComposer extends StatefulWidget {
  const StoryComposer(
      {super.key,
      required this.api,
      this.initialPhoto,
      this.report,
      this.initialCaption = ''});
  final XFile? initialPhoto;
  final String initialCaption;
  final Map<String, dynamic>? report;
  final SquadService api;
  @override
  State<StoryComposer> createState() => StoryComposerState();
}

class StoryComposerState extends State<StoryComposer> {
  final caption = TextEditingController();
  final video = TextEditingController();
  final keyValue =
      'story-${List.generate(16, (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
  XFile? photo;
  List<dynamic> tracks = [];
  Map<String, dynamic>? track;
  bool busy = false;
  bool loadingTracks = true;
  String? catalogError;
  @override
  void initState() {
    super.initState();
    photo = widget.initialPhoto;
    caption.text = widget.initialCaption;
    catalog();
  }

  Future<void> catalog() async {
    if (mounted) setState(() => loadingTracks = true);
    try {
      final result = await widget.api.request('GET', '/v1/tracks');
      if (mounted)
        setState(() {
          tracks = result['tracks'] ?? [];
          catalogError = null;
        });
    } catch (_) {
      if (mounted)
        setState(() => catalogError = 'Não foi possível carregar o catálogo.');
    } finally {
      if (mounted) setState(() => loadingTracks = false);
    }
  }

  @override
  void dispose() {
    caption.dispose();
    video.dispose();
    super.dispose();
  }

  Future<void> pick(ImageSource source) async {
    final isCamera = source == ImageSource.camera;
    try {
      if (isCamera) await StoryPhotoCaptureRecovery.markPending();
      final selected = await pickAppPhoto(context, source: source);
      if (selected != null && mounted) setState(() => photo = selected);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Não foi possível abrir a câmera ou galeria.')));
    } finally {
      if (isCamera) await StoryPhotoCaptureRecovery.clearPending();
    }
  }

  Future<void> localAudio() async {
    try {
      final picked = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['mp3', 'm4a', 'ogg', 'wav'],
          withData: true);
      if (picked == null || !mounted) return;
      final file = picked.files.single;
      if (file.size > 15 * 1024 * 1024)
        throw const AccountException('Escolha um áudio de até 15 MB.');
      final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
                  title: const Text('Áudio do celular'),
                  content: Text(
                      'Usar “${file.name}” neste story? Escolha apenas músicas de licença aberta ou de sua autoria. O arquivo ficará disponível para você e para quem puder ver o story.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Usar este áudio'))
                  ]));
      if (confirmed != true || !mounted) return;
      setState(() => busy = true);
      final selected = await widget.api.uploadAudio(
          XFile.fromData(file.bytes!, name: file.name),
          filename: file.name);
      if (mounted)
        setState(() {
          tracks.removeWhere((t) => t['id'] == selected['id']);
          tracks.add(selected);
          track = selected;
        });
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> chooseMusic() async {
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => _MusicPicker(tracks: tracks, api: widget.api));
    if (selected != null && mounted)
      setState(() => track = selected.isEmpty ? null : selected);
  }

  Future<void> publish() async {
    setState(() => busy = true);
    try {
      final reference =
          video.text.trim().isEmpty ? null : SocialVideo.parse(video.text);
      if (video.text.trim().isNotEmpty && reference == null)
        throw const AccountException(
            'Use um link válido do YouTube, TikTok, Instagram ou Kwai.');
      final image = photo ??
          (widget.report != null
              ? await reportCover(widget.report!)
              : await videoCover(reference!));
      await widget.api.publish(image, caption.text.trim(), track, keyValue,
          report: widget.report, videoUrl: reference?.original.toString());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !busy,
      child: Scaffold(
          appBar: AppBar(title: const Text('Publicar story')),
          body: ListView(padding: const EdgeInsets.all(20), children: [
            Text('Um momento do seu treino.',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text(
                'Foto, legenda e uma música para acompanhar. Disponível no squad por 24 horas.'),
            const SizedBox(height: 24),
            Material(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: Column(children: [
                  ListTile(
                      enabled: !busy,
                      contentPadding: const EdgeInsets.all(16),
                      leading: const Icon(Icons.camera_alt_outlined),
                      title: const Text('Registrar agora'),
                      subtitle: const Text('Abra a câmera e capture o treino'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => pick(ImageSource.camera)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                      enabled: !busy,
                      contentPadding: const EdgeInsets.all(16),
                      leading: const Icon(Icons.photo_library_outlined),
                      title: const Text('Escolher da galeria'),
                      subtitle: const Text('Use uma foto que você já tirou'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => pick(ImageSource.gallery)),
                ])),
            if (widget.report != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: const Text('Relatório completo anexado'),
                subtitle: const Text(
                    'O squad poderá ver suas séries, cargas e observações. Toque para revisar.'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            WorkoutReportPage(report: widget.report!))),
              ),
            if (photo != null)
              FutureBuilder(
                  future: photo!.readAsBytes(),
                  builder: (context, snapshot) => snapshot.hasData
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Image.memory(snapshot.data!,
                              height: 260, fit: BoxFit.contain))
                      : const LinearProgressIndicator()),
            TextField(
                controller: video,
                enabled: !busy,
                decoration: const InputDecoration(
                    labelText: 'Vídeo de referência (opcional)',
                    hintText:
                        'Cole um link do YouTube, TikTok, Instagram ou Kwai',
                    prefixIcon: Icon(Icons.video_library_outlined)),
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 16),
            TextField(
                controller: caption,
                enabled: !busy,
                maxLength: 300,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Legenda')),
            const SizedBox(height: 20),
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.music_note_outlined),
                title:
                    Text(track == null ? 'Escolher música' : track!['title']),
                subtitle: Text(track == null
                    ? 'Catálogo aberto ou áudios já enviados'
                    : track!['artist']),
                trailing: const Icon(Icons.chevron_right),
                onTap: busy || loadingTracks ? null : chooseMusic),
            OutlinedButton.icon(
                onPressed: busy ? null : localAudio,
                icon: const Icon(Icons.audio_file_outlined),
                label: const Text('Escolher áudio do celular')),
            if (loadingTracks)
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text('Carregando músicas…'),
                  ]))
            else if (tracks.isEmpty && catalogError == null)
              const Text('O catálogo ainda não tem músicas disponíveis.'),
            if (catalogError != null)
              TextButton(
                  onPressed: catalog,
                  child: Text('$catalogError Tentar novamente')),
            const SizedBox(height: 24),
          ]),
          // Botao principal fixo no rodape: nunca cortado nem empurrado
          // pelo estado de carregamento das musicas.
          bottomNavigationBar: SafeArea(
              child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: BoxDecoration(
                      color: context.surfaceColor,
                      border: Border(top: BorderSide(color: context.divider))),
                  child: FilledButton(
                      onPressed: busy ||
                              (photo == null &&
                                  video.text.trim().isEmpty &&
                                  widget.report == null)
                          ? null
                          : publish,
                      child:
                          Text(busy ? 'Publicando…' : 'Publicar no squad'))))));
}

class _MusicPicker extends StatefulWidget {
  const _MusicPicker({required this.tracks, required this.api});
  final List<dynamic> tracks;
  final SquadService api;
  @override
  State<_MusicPicker> createState() => _MusicPickerState();
}

class _MusicPickerState extends State<_MusicPicker> {
  String search = '';
  String? playing;
  String? loading;
  final player = AudioPlayer();
  Timer? timer;
  int sequence = 0;
  @override
  void dispose() {
    sequence++;
    timer?.cancel();
    player.dispose();
    super.dispose();
  }

  Future<void> preview(dynamic track) async {
    final current = ++sequence;
    try {
      timer?.cancel();
      await player.stop();
      if (playing == track['id']) {
        if (mounted) setState(() => playing = null);
        return;
      }
      setState(() {
        playing = null;
        loading = track['id'];
      });
      final response = await widget.api.client
          .get(widget.api.url(track['audio_url']),
              headers: await widget.api.headers())
          .timeout(const Duration(seconds: 90));
      if (!mounted || current != sequence) return;
      if (response.statusCode != 200) throw Exception('Áudio indisponível');
      await player.setAudioContext(mediaAudioContext());
      await player.play(BytesSource(response.bodyBytes), volume: .25);
      if (!mounted || current != sequence) return;
      setState(() {
        playing = track['id'];
        loading = null;
      });
      timer = Timer(const Duration(seconds: 15), () async {
        await player.stop();
        if (mounted) setState(() => playing = null);
      });
    } catch (_) {
      if (mounted && current == sequence) {
        setState(() => loading = null);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Não foi possível tocar a prévia.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .8,
          child: Column(children: [
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                    decoration: const InputDecoration(
                        labelText: 'Buscar título ou artista',
                        prefixIcon: Icon(Icons.search)),
                    onChanged: (v) =>
                        setState(() => search = v.toLowerCase()))),
            ListTile(
                title: const Text('Sem música'),
                onTap: () => Navigator.pop(context, <String, dynamic>{})),
            Expanded(
                child: ListView(children: [
              for (final t in widget.tracks.where((t) =>
                  ('${t['title']} ${t['artist']}')
                      .toLowerCase()
                      .contains(search)))
                ListTile(
                    title: Text(t['title']),
                    subtitle: Text(t['artist']),
                    onTap: () =>
                        Navigator.pop(context, Map<String, dynamic>.from(t)),
                    trailing: IconButton(
                        tooltip: 'Ouvir prévia',
                        onPressed: () => preview(t),
                        icon: loading == t['id']
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : Icon(playing == t['id']
                                ? Icons.stop
                                : Icons.play_arrow))),
              if (widget.tracks.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'Ainda não há faixas no catálogo. Você pode escolher um áudio do celular.'))
            ])),
          ])));
}
