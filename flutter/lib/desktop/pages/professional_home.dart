import '../widgets/dian_accent.dart';
import '../widgets/refresh_wrapper.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../common.dart';
import '../../common/formatter/id_formatter.dart';
import '../../common/widgets/peer_tab_page.dart';
import '../../consts.dart';
import '../../models/peer_model.dart';
import '../../models/peer_tab_model.dart';
import '../../models/platform_model.dart';
import '../../models/server_model.dart';
import '../../models/state_model.dart';
import '../widgets/dian_brand.dart';
import '../widgets/professional_design.dart';
import 'connection_page.dart';
import 'professional_id.dart';
import 'desktop_setting_page.dart';

class ProfessionalHome extends StatefulWidget {
  const ProfessionalHome({super.key, required this.stopped});
  final RxBool stopped;
  @override
  State<ProfessionalHome> createState() => _ProfessionalHomeState();
}

class _ProfessionalHomeState extends State<ProfessionalHome>
    with WidgetsBindingObserver {
  Future<void> changeAccent(bool warm) async {
    await bind.mainSetLocalOption(
        key: 'dian-professional-accent', value: warm ? 'orange' : 'blue');
    DianAccent.orange = warm;
    if (mounted) RefreshWrapper.of(context)?.rebuild();
  }

  Color get blue => dianBlue;
  Color get navy => dianNavy;
  static const gap = SizedBox(width: 14, height: 14);
  static const icons = [
    Icons.home_outlined,
    Icons.schedule,
    Icons.contacts_outlined,
    Icons.star_border,
    Icons.device_hub,
    Icons.folder_outlined,
    Icons.settings_outlined,
    Icons.info_outline
  ];
  static const faNames = [
    'خانه',
    'اتصالات اخیر',
    'دفترچه آدرس',
    'علاقه‌مندی‌ها',
    'شبکه',
    'انتقال فایل',
    'تنظیمات',
    'درباره نرم‌افزار'
  ];
  static const enNames = [
    'Home',
    'Recent sessions',
    'Address book',
    'Favorites',
    'Network',
    'File transfer',
    'Settings',
    'About'
  ];
  static const tabs = {
    1: PeerTabIndex.recent,
    3: PeerTabIndex.fav,
    4: PeerTabIndex.lan
  };
  final target = TextEditingController();
  final focus = FocusNode();
  late final version = bind.mainGetVersion();
  late final warning = buildPresetPasswordWarning();
  Timer? timer;
  String server = '';
  int page = 0;
  bool reveal = false;
  bool fa = true;
  bool dark = false;
  Color get accent => dark
      ? (DianAccent.orange ? DianAccent.highlight : Colors.lightBlueAccent)
      : blue;
  String tr(String f, String e) => fa ? f : e;
  String label(int i) => (fa ? faNames : enNames)[i];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    gFFI.serverModel.serverPasswd.addListener(hidePassword);
    bind.mainLoadRecentPeers();
    refreshServer();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => refreshServer());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (bind.mainGetLocalOption(key: kCommConfKeyLang).isEmpty &&
          !isOptionFixed(kCommConfKeyLang)) language('fa');
      if (bind.mainGetLocalOption(key: kCommConfKeyTheme).isEmpty &&
          !isOptionFixed(kCommConfKeyTheme)) {
        MyTheme.changeDarkMode(ThemeMode.light);
      }
    });
  }

  Future<void> refreshServer() async {
    try {
      final value = await bind.mainGetOption(key: 'custom-rendezvous-server');
      if (mounted && value != server) setState(() => server = value);
    } catch (_) {
      if (mounted && server.isNotEmpty) setState(() => server = '');
    }
  }

  Future<void> language(String code) async {
    await bind.mainSetLocalOption(key: kCommConfKeyLang, value: code);
    bind.mainChangeLanguage(lang: code);
    if (mounted) setState(() {});
    await reloadAllWindows();
  }

  void hidePassword() {
    if (mounted && reveal) setState(() => reveal = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) hidePassword();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    gFFI.serverModel.serverPasswd.removeListener(hidePassword);
    timer?.cancel();
    focus.dispose();
    target.dispose();
    super.dispose();
  }

  void start(bool files, [String? id]) {
    final value = id ?? professionalId(target.text);
    if (value.isEmpty) {
      setState(() => page = files ? 5 : 0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focus.requestFocus();
      });
      return;
    }
    connect(context, value, isFileTransfer: files);
  }

  void settings(SettingsTabKey key) {
    if (bind.isDisableSettings() || !DesktopSettingPage.tabKeys.contains(key)) {
      showToast(tr('این گزینه در دسترس نیست', 'Option unavailable'));
      return;
    }
    hidePassword();
    DesktopSettingPage.switch2page(key);
  }

  void go(int i) {
    if (i == 2) {
      hidePassword();
      showProfessionalUnavailable(context, fa);
      return;
    }
    if (i >= 6) {
      settings(i == 7 ? SettingsTabKey.about : SettingsTabKey.general);
      return;
    }
    final index = tabs[i]?.index;
    if (index != null) {
      final model = gFFI.peerTabModel;
      if (!model.isEnabled[index] ||
          (!model.isVisibleEnabled[index] &&
              isOptionFixed(kOptionPeerTabVisible))) {
        showToast(tr('این قابلیت غیرفعال است', 'Feature disabled'));
        return;
      }
      if (!model.isVisibleEnabled[index]) model.setTabVisible(index, true);
      model.setCurrentTab(index);
    }
    setState(() {
      page = i;
      reveal = false;
    });
    if (i == 5) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focus.requestFocus();
      });
    }
    if (i == 0) bind.mainLoadRecentPeers();
  }

  Widget caption(String text,
          {double size = 17, Color? color, bool bold = true}) =>
      Text(text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontFamily: fa ? 'Vazirmatn' : 'Segoe UI',
              fontFamilyFallback: const ['Vazirmatn'],
              fontSize: size,
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400));
  Widget card(Widget child, {double padding = 16}) => Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      DianAccent.tone(0xff1d3755, 0xff47362c),
                      DianAccent.tone(0xff162740, 0xff392b24)
                    ]
                  : [
                      DianAccent.tone(0xfafafcff, 0xfafffcf8),
                      DianAccent.tone(0xcaeef5ff, 0xcafff4e7)
                    ]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white30),
          boxShadow: const [
            BoxShadow(
                color: Color(0x1d295992), blurRadius: 16, offset: Offset(0, 4))
          ]),
      child: child);
  Widget sidebar() => ColoredBox(
      color: navy,
      child: LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
              child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 40, 12, 16),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(children: [
                              for (int i = 0; i < icons.length; i++)
                                Material(
                                    borderRadius: BorderRadius.circular(10),
                                    color: (tabs.containsKey(page)
                                            ? tabs[i]?.index ==
                                                gFFI.peerTabModel.currentTab
                                            : i == page)
                                        ? DianAccent.tone(
                                            0xff085cca, 0xffc2410c)
                                        : Colors.transparent,
                                    child: InkWell(
                                        hoverColor: dianMenuHover,
                                        focusColor: dianMenuHover,
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: () => go(i),
                                        child: SizedBox(
                                            height: 57,
                                            child: Row(children: [
                                              const SizedBox(width: 12),
                                              Icon(icons[i],
                                                  color: Colors.white,
                                                  size: 26),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                  child: caption(label(i),
                                                      color: Colors.white,
                                                      size: 16))
                                            ]))))
                            ]),
                            Column(children: [
                              gap,
                              DianPicker(fa: fa, onChanged: changeAccent),
                              const SizedBox(height: 6),
                              Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: ToggleButtons(
                                      borderRadius: BorderRadius.circular(26),
                                      borderColor: Colors.white38,
                                      selectedBorderColor: Colors.white38,
                                      fillColor: Colors.white,
                                      color: Colors.white,
                                      selectedColor: navy,
                                      isSelected: [!dark, dark],
                                      onPressed:
                                          isOptionFixed(kCommConfKeyTheme)
                                              ? null
                                              : (i) => MyTheme.changeDarkMode(
                                                  i == 0
                                                      ? ThemeMode.light
                                                      : ThemeMode.dark),
                                      children: const [
                                        Icon(Icons.light_mode_outlined),
                                        Icon(Icons.dark_mode)
                                      ])),
                              gap,
                              Container(
                                  width: 118,
                                  height: 46,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white38),
                                      borderRadius: BorderRadius.circular(9),
                                      color: Colors.white.withOpacity(.05)),
                                  child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: DropdownButton<String>(
                                          isExpanded: true,
                                          underline: const SizedBox.shrink(),
                                          iconEnabledColor: Colors.white,
                                          icon: const Icon(Icons.expand_more),
                                          value: fa ? 'fa' : 'en',
                                          dropdownColor: navy,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontFamily: "Vazirmatn"),
                                          onChanged:
                                              isOptionFixed(kCommConfKeyLang)
                                                  ? null
                                                  : (v) {
                                                      if (v != null) {
                                                        language(v);
                                                      }
                                                    },
                                          items: const [
                                            DropdownMenuItem(
                                                value: 'fa', child: Text('FA')),
                                            DropdownMenuItem(
                                                value: 'en', child: Text('EN'))
                                          ]))),
                              FutureBuilder<String>(
                                  future: version,
                                  builder: (_, v) => caption(v.data ?? '',
                                      size: 13,
                                      color: Colors.white60,
                                      bold: false))
                            ])
                          ]))))));
  Widget destination() => card(
      Column(children: [
        Row(children: [
          Icon(Icons.desktop_windows_outlined, color: accent, size: 32),
          gap,
          Expanded(
              child: caption(
                  page == 5
                      ? label(5)
                      : tr(
                          'اتصال به سیستم دیگر', 'Connect to another computer'),
                  size: 23))
        ]),
        const SizedBox(height: 32),
        RawAutocomplete<Peer>(
            textEditingController: target,
            focusNode: focus,
            displayStringForOption: (p) => p.id,
            optionsBuilder: (value) {
              final query = professionalId(value.text).toLowerCase();
              if (query.isEmpty) return const <Peer>[];
              return gFFI.recentPeersModel.peers
                  .where((p) =>
                      p.id.contains(query) ||
                      p.hostname.toLowerCase().contains(query) ||
                      p.alias.toLowerCase().contains(query))
                  .take(5);
            },
            optionsViewBuilder: (_, select, options) => Align(
                alignment: AlignmentDirectional.topStart,
                child: Material(
                    elevation: 6,
                    child: SizedBox(
                        width: 300,
                        child: ListView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            children: [
                              for (final p in options)
                                ListTile(
                                    title: Text(
                                        p.alias.isEmpty ? p.hostname : p.alias),
                                    subtitle: Text(p.id),
                                    onTap: () => select(p))
                            ])))),
            fieldViewBuilder: (_, c, f, submit) => TextField(
                controller: c,
                focusNode: f,
                textDirection: TextDirection.ltr,
                textAlign: fa ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                    fontSize: 20, fontFamily: fa ? "Vazirmatn" : "Segoe UI"),
                onSubmitted: (_) {
                  start(page == 5);
                },
                decoration: InputDecoration(
                    fillColor: dark ? navy : Colors.white70,
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: accent.withOpacity(.65))),
                    hintStyle: TextStyle(
                        fontFamily: fa ? "Vazirmatn" : "Segoe UI",
                        color: dark ? Colors.white70 : Colors.blueGrey),
                    prefixIcon: const Icon(Icons.person_outline),
                    hintText:
                        tr('شناسه سیستم مقصد را وارد کنید', 'Enter remote ID'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12))))),
        const SizedBox(height: 26),
        Row(children: [
          for (final files in [false, true]) ...[
            if (files) gap,
            Expanded(
                child: SizedBox(
                    height: 58,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: files == (page == 5)
                                    ? [
                                        DianAccent.tone(0xff0a70ff, 0xffd64b0b),
                                        DianAccent.tone(0xff0043cc, 0xff9a3008)
                                      ]
                                    : dark
                                        ? [navy, navy]
                                        : [
                                            DianAccent.tone(
                                                0xffe6efff, 0xffffedd5),
                                            DianAccent.tone(
                                                0xffeaf2ff, 0xfffff7ed)
                                          ])),
                        child: TextButton.icon(
                            style: TextButton.styleFrom(
                                side: BorderSide(
                                    color: files == (page == 5)
                                        ? blue
                                        : accent.withOpacity(.18)),
                                foregroundColor: files == (page == 5)
                                    ? Colors.white
                                    : accent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            onPressed: () => start(files),
                            icon: Icon(
                                files ? Icons.folder_outlined : Icons.shuffle,
                                size: 28),
                            label: FittedBox(
                                child: caption(
                                    files
                                        ? label(5)
                                        : tr('اتصال ریموت', 'Remote desktop'),
                                    size: 19))))))
          ]
        ])
      ]),
      padding: 20);
  Widget identity() {
    final model = gFFI.serverModel;
    return AnimatedBuilder(
        animation: model,
        builder: (_, child) {
          final enabled = !widget.stopped.value &&
              model.approveMode != 'click' &&
              model.verificationMethod != kUsePermanentPassword;
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                    child: card(Column(children: [
                  for (final password in [false, true]) ...[
                    if (password) const Divider(),
                    Row(children: [
                      Icon(
                          password
                              ? Icons.lock_outline
                              : Icons.desktop_windows_outlined,
                          color: accent),
                      gap,
                      Expanded(
                          child: caption(password
                              ? tr('رمز اتصال', 'Temporary password')
                              : tr('شناسه این سیستم', 'This computer ID'))),
                      if (password && !bind.isDisableSettings())
                        IconButton(
                            tooltip: translate('Set permanent password'),
                            onPressed: () => settings(SettingsTabKey.safety),
                            icon: Icon(Icons.settings_outlined,
                                color: accent, size: 18))
                    ]),
                    Expanded(
                        child: Row(children: [
                      Expanded(
                          child: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: password
                                  ? model.serverPasswd
                                  : model.serverId,
                              builder: (_, v, child) => FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: caption(
                                          password
                                              ? (!enabled
                                                  ? '—'
                                                  : reveal
                                                      ? v.text
                                                      : v.text.isEmpty
                                                          ? ''
                                                          : '••••••')
                                              : formatID(v.text),
                                          size: password ? 26 : 36))))),
                      if (password)
                        IconButton(
                            tooltip: translate('Password'),
                            onPressed: enabled
                                ? () => setState(() => reveal = !reveal)
                                : null,
                            icon: Icon(
                                reveal
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: accent)),
                      IconButton(
                          tooltip: translate(
                              password ? 'Refresh Password' : 'Copy ID'),
                          onPressed: password
                              ? (enabled
                                  ? () {
                                      setState(() => reveal = false);
                                      bind.mainUpdateTemporaryPassword();
                                    }
                                  : null)
                              : () async {
                                  if (model.serverId.text.isEmpty ||
                                      model.serverId.text ==
                                          translate('Generating ...')) return;
                                  await Clipboard.setData(ClipboardData(
                                      text: trimID(model.serverId.text)));
                                  showToast(translate('Copied'));
                                },
                          icon: Icon(
                              password ? Icons.refresh : Icons.copy_outlined,
                              color: accent))
                    ]))
                  ]
                ]))),
                const SizedBox(height: 8),
                card(
                    Row(children: [
                      Icon(Icons.dns_outlined, color: accent),
                      gap,
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            caption(tr('سرور اتصال', 'ID server'), size: 13),
                            caption(server, size: 15)
                          ])),
                      status()
                    ]),
                    padding: 10)
              ]);
        });
  }

  Widget status() => Obx(() {
        final ready = stateGlobal.svcStatus.value == SvcStatus.ready &&
            !widget.stopped.value;
        return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
                color: (ready ? Colors.green : Colors.orange).withOpacity(.14),
                borderRadius: BorderRadius.circular(15)),
            child: caption(
                ready
                    ? tr('متصل', 'Ready')
                    : widget.stopped.value
                        ? tr('متوقف', 'Stopped')
                        : tr('آماده نیست', 'Not ready'),
                size: 13,
                color: ready
                    ? (dark ? Colors.greenAccent : Colors.green.shade800)
                    : null));
      });
  String sessionTime(int? millis) {
    final now = DateTime.now();
    if (millis == null || millis <= 0 || millis > now.millisecondsSinceEpoch) {
      return '';
    }
    final time = DateTime.fromMillisecondsSinceEpoch(millis);
    String two(int value) => value.toString().padLeft(2, '0');
    final clock = '${two(time.hour)}:${two(time.minute)}';
    if (DateUtils.isSameDay(now, time)) return '${tr("امروز", "Today")} $clock';
    if (DateUtils.isSameDay(DateTime(now.year, now.month, now.day - 1), time)) {
      return '${tr("دیروز", "Yesterday")} $clock';
    }
    return '${time.year}/${two(time.month)}/${two(time.day)}';
  }

  Widget recent() => card(Column(children: [
        Row(children: [
          Icon(Icons.schedule, color: accent),
          gap,
          Expanded(child: caption(label(1), size: 19)),
          TextButton(
              onPressed: () => go(1), child: Text(tr('مشاهده همه', 'View all')))
        ]),
        Expanded(
            child: AnimatedBuilder(
                animation: gFFI.recentPeersModel,
                builder: (_, child) {
                  final peers = gFFI.recentPeersModel.peers;
                  if (peers.isEmpty) {
                    return Center(
                        child: caption(
                            tr('اتصال اخیری وجود ندارد', 'No recent sessions'),
                            bold: false));
                  }
                  return Column(children: [
                    for (final p in peers.take(3))
                      Expanded(
                          child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              decoration: BoxDecoration(
                                  color: blue.withOpacity(.055),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Row(children: [
                                gap,
                                Icon(
                                    p.platform == 'Android' ||
                                            p.platform == 'iOS'
                                        ? Icons.smartphone
                                        : Icons.desktop_windows_outlined,
                                    color: accent),
                                gap,
                                Expanded(
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      caption(
                                          p.alias.isNotEmpty
                                              ? p.alias
                                              : p.hostname.isEmpty
                                                  ? p.username
                                                  : p.hostname,
                                          size: 16),
                                      Text(formatID(p.id),
                                          textDirection: TextDirection.ltr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis)
                                    ])),
                                if (p.lastSessionMs != null)
                                  Expanded(
                                      child: Tooltip(
                                          message: sessionTime(p.lastSessionMs),
                                          child: caption(
                                              sessionTime(p.lastSessionMs),
                                              size: 14,
                                              bold: false))),
                                PopupMenuButton<int>(
                                    onSelected: (i) {
                                      if (i == 0) {
                                        start(true, p.id);
                                      } else {
                                        Clipboard.setData(
                                            ClipboardData(text: p.id));
                                      }
                                    },
                                    itemBuilder: (_) => [
                                          PopupMenuItem(
                                              value: 0, child: Text(label(5))),
                                          PopupMenuItem(
                                              value: 1,
                                              child: Text(translate('Copy ID')))
                                        ]),
                                IconButton(
                                    tooltip: translate('Connect'),
                                    onPressed: () => start(false, p.id),
                                    icon: Icon(Icons.play_arrow, color: accent))
                              ])))
                  ]);
                }))
      ]));
  Widget quick() => card(Column(children: [
        caption(tr('دسترسی سریع', 'Quick access'), size: 19),
        gap,
        for (final pair in [
          [3, 2],
          [6, 5]
        ]) ...[
          if (pair.first == 6) gap,
          Expanded(
              child: Row(children: [
            for (final i in pair) ...[
              if (i == pair.last) gap,
              Expanded(child: Builder(builder: (_) {
                final color = {
                  2: blue,
                  3: Colors.amber,
                  5: Colors.green,
                  6: Colors.deepPurple
                }[i]!;
                return Material(
                    color: color.withOpacity(.12),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                        onTap: () => go(i),
                        child: SizedBox.expand(
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                              Icon(i == 3 ? Icons.star : icons[i],
                                  size: 30,
                                  color: dark
                                      ? Color.lerp(color, Colors.white, .4)
                                      : color),
                              FittedBox(child: caption(label(i), size: 15))
                            ]))));
              }))
            ]
          ]))
        ]
      ]));
  Widget peerSection() {
    final model = gFFI.peerTabModel;
    return AnimatedBuilder(
        animation: model,
        child: PeerTabPage(key: ValueKey(page)),
        builder: (_, child) {
          final current = model.currentTab;
          final item = tabs.entries
              .firstWhere((entry) => entry.value.index == current,
                  orElse: () => const MapEntry(-1, PeerTabIndex.group))
              .key;
          return ProfessionalSection(
            title: item < 0 ? model.tabTooltip(current) : label(item),
            icon: item < 0 ? Icons.groups_outlined : icons[item],
            child: child!,
          );
        });
  }

  Widget dashboard() => ProfessionalDashboard(
      fa: fa,
      warning: warning,
      destination: destination(),
      identity: identity(),
      recent: recent(),
      quick: quick());
  @override
  Widget build(BuildContext context) {
    fa = bind.mainGetLocalOption(key: kCommConfKeyLang) != 'en';
    dark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
        textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
        child: DefaultTextStyle(
            style: TextStyle(
                fontFamily: fa ? 'Vazirmatn' : 'Segoe UI',
                fontFamilyFallback: const ['Vazirmatn'],
                color: dark ? Colors.white : navy),
            child: ColoredBox(
                color: dark
                    ? DianAccent.tone(0xff10213a, 0xff291f1b)
                    : DianAccent.tone(0xffdfeafa, 0xffffebd5),
                child: Column(children: [
                  Expanded(
                      child: Row(children: [
                    SizedBox(
                        width:
                            MediaQuery.sizeOf(context).width < 1100 ? 182 : 212,
                        child: AnimatedBuilder(
                            animation: gFFI.peerTabModel,
                            builder: (_, __) => sidebar())),
                    Expanded(
                        child: tabs.containsKey(page)
                            ? peerSection()
                            : dashboard())
                  ])),
                  SizedBox(
                      height: 46,
                      child: Row(children: [
                        gap,
                        Icon(Icons.dns_outlined, color: accent),
                        gap,
                        ConstrainedBox(
                            constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * .17),
                            child: caption(server, size: 14, bold: false)),
                        gap,
                        if (MediaQuery.sizeOf(context).width > 950)
                          caption('DIAN EasyDesk Professional',
                              size: 14, bold: false),
                        const Expanded(
                            flex: 4,
                            child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: OnlineStatusWidget())),
                        gap
                      ]))
                ]))));
  }
}
