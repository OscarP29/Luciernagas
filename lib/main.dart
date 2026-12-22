import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const ink = Color(0xFF111311);
const lime = Color(0xFFB4CC5C);
const background = Color(0xFFF2FBE3);

void main() => runApp(const LuciernagasApp());

class LuciernagasApp extends StatelessWidget {
  const LuciernagasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luciernagas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: lime, surface: background),
        scaffoldBackgroundColor: background,
        useMaterial3: true,
      ),
      home: const LaunchScreen(),
    );
  }
}

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  static const channel = MethodChannel('luciernagas/download');
  bool? seenWelcome;

  @override
  void initState() {
    super.initState();
    _loadWelcomeState();
  }

  Future<void> _loadWelcomeState() async {
    var seen = false;
    try {
      seen = await channel.invokeMethod<bool>('hasSeenWelcome') ?? false;
    } on PlatformException {
      // Si no se puede leer, se muestra la bienvenida sin bloquear la app.
    } on MissingPluginException {
      // Permite ejecutar la interfaz sin plataforma nativa en pruebas.
    }
    if (mounted) setState(() => seenWelcome = seen);
  }

  @override
  Widget build(BuildContext context) {
    if (seenWelcome == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return seenWelcome! ? const HomeScreen() : const WelcomeScreen();
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(24)),
                  child: const Icon(Icons.auto_awesome_rounded, color: lime, size: 34),
                ),
                const SizedBox(height: 48),
                Text('Hola, esto es\nLuciernagas.', style: text.headlineLarge?.copyWith(
                  color: ink, fontWeight: FontWeight.w800, height: 1.12, letterSpacing: -1,
                )),
                const SizedBox(height: 16),
                Text('Un espacio para guardar videos que quieras volver a ver.',
                    style: text.bodyLarge?.copyWith(color: const Color(0xFF46513A), height: 1.5)),
                const SizedBox(height: 32),
                const Text('Guarda únicamente videos propios o para los que tengas permiso.',
                    style: TextStyle(color: Color(0xFF46513A), height: 1.5)),
                const SizedBox(height: 32),
                SizedBox(width: double.infinity, child: FilledButton(
                  onPressed: () async {
                    try {
                      await const MethodChannel('luciernagas/download').invokeMethod<void>('setSeenWelcome');
                    } on PlatformException {
                      // Se puede continuar aunque no se haya podido guardar.
                    } on MissingPluginException {
                      // Permite ejecutar la interfaz sin plataforma nativa en pruebas.
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
                    );
                  },
                  style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17)),
                  child: const Text('Comenzar'),
                )),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const channel = MethodChannel('luciernagas/download');
  final link = TextEditingController();
  int selected = 0;
  bool downloading = false;
  double progress = 0;
  String quality = 'best';
  List<dynamic> history = [];

  @override
  void initState() {
    super.initState();
    channel.setMethodCallHandler(_onNativeEvent);
    _loadHistory();
    _loadSharedLink();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final status = await channel.invokeMapMethod<String, dynamic>('status');
      if (mounted && status != null) {
        setState(() {
          downloading = status['active'] == true;
          progress = (status['progress'] as num?)?.toDouble() ?? 0;
        });
      }
    } on MissingPluginException {
      // El servicio Android no existe en las pruebas de widgets.
    }
  }

  Future<void> _loadSharedLink() async {
    try {
      final value = await channel.invokeMethod<String>('takeSharedLink');
      if (mounted && value != null) _applySharedLink(value);
    } on MissingPluginException {
      // Las pruebas de widgets pueden ejecutarse sin el motor Android.
    }
  }

  void _applySharedLink(String value) {
    final match = RegExp(r'https?://\S+').firstMatch(value);
    if (match != null) setState(() { link.text = match.group(0)!; selected = 0; });
  }

  Future<void> _loadHistory() async {
    try {
      final raw = await channel.invokeMethod<String>('history');
      if (mounted && raw != null) setState(() => history = jsonDecode(raw) as List<dynamic>);
    } on MissingPluginException {
      // Sin historial nativo en pruebas de widgets.
    }
  }

  Future<void> _onNativeEvent(MethodCall call) async {
    if (!mounted) return;
    switch (call.method) {
      case 'sharedLink':
        _applySharedLink(call.arguments as String);
      case 'progress':
        setState(() => progress = (call.arguments as num).toDouble());
      case 'complete':
        setState(() { downloading = false; progress = 100; });
        await _loadHistory();
        if (mounted) _message('Video guardado en Descargas/Luciernagas.');
      case 'failure':
        setState(() => downloading = false);
        await _loadHistory();
        if (!mounted) return;
        _message(call.arguments as String);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    channel.setMethodCallHandler(null);
    link.dispose();
    super.dispose();
  }

  Future<void> pasteLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    if (data?.text?.isNotEmpty == true) {
      link.text = data!.text!;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay texto para pegar.')),
      );
    }
  }

  Future<void> checkLink() async {
    final uri = Uri.tryParse(link.text.trim());
    final valid = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    if (!valid) {
      _message('Introduce un enlace válido que empiece por http o https.');
      return;
    }
    setState(() { downloading = true; progress = 0; });
    try {
      await channel.invokeMethod<void>('download', {'url': link.text.trim(), 'quality': quality});
    } on PlatformException catch (error) {
      if (mounted) { setState(() => downloading = false); _message(error.message ?? 'No se pudo iniciar la descarga.'); }
    } on MissingPluginException {
      if (mounted) { setState(() => downloading = false); _message('El motor de descarga no está disponible.'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pages = [
      _inicio(),
      _historyPage(),
      _settingsPage(),
    ];
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: reduceMotion ? 0 : 220),
          switchInCurve: Curves.easeOutCubic,
          child: KeyedSubtree(key: ValueKey(selected), child: pages[selected]),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEBAF),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.history_rounded), label: 'Historial'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Ajustes'),
        ],
      ),
    );
  }

  Widget _settingsPage() {
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text('Ajustes', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 20),
      const ListTile(
        leading: Icon(Icons.folder_outlined),
        title: Text('Carpeta de descargas'),
        subtitle: Text('Descargas / Luciernagas'),
      ),
      ListTile(
        leading: const Icon(Icons.system_update_alt_rounded),
        title: const Text('Buscar versiones'),
        subtitle: const Text('Comprobar la última versión publicada en GitHub'),
        trailing: const Icon(Icons.refresh_rounded),
        onTap: () async {
          try {
            _message('Buscando versiones…');
            final info = await channel.invokeMapMethod<String, dynamic>('checkUpdates');
            if (!mounted) return;
            final status = info?['status'];
            final description = switch (status) {
              'update' => 'Hay una nueva versión: ${info?['tag']}.',
              'current' => 'Ya tienes la versión más reciente publicada.',
              'no_release' => 'Todavía no hay versiones publicadas.',
              'unknown_version' => 'Hay una publicación, pero no se pudo comparar su versión.',
              _ => 'No se pudieron consultar las versiones. Revisa la conexión.',
            };
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(description),
              action: status == 'update' || status == 'unknown_version'
                  ? SnackBarAction(label: 'Ver', onPressed: () => channel.invokeMethod<void>('openReleases'))
                  : null,
            ));
          } on PlatformException {
            if (mounted) _message('No se pudo abrir el navegador.');
          }
        },
      ),
      const ListTile(
        leading: Icon(Icons.info_outline_rounded),
        title: Text('Información'),
        subtitle: Text('Versión de prueba. Las descargas pueden fallar según la plataforma y la conexión.'),
      ),
    ]);
  }

  Widget _historyPage() {
    if (history.isEmpty) {
      return const _InfoPage(icon: Icons.history_rounded, title: 'Tu historial',
          description: 'Tus videos descargados aparecerán aquí.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: history.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(padding: const EdgeInsets.only(bottom: 20),
            child: Text('Tu historial', style: Theme.of(context).textTheme.headlineMedium));
        }
        final item = history[index - 1] as Map<String, dynamic>;
        final date = DateTime.fromMillisecondsSinceEpoch(item['date'] as int);
        final failed = item['status'] == 'failed' || item['status'] == 'cancelled';
        return ListTile(
          leading: Icon(failed ? Icons.error_outline_rounded : Icons.movie_outlined),
          title: Text(item['name'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('${date.day}/${date.month}/${date.year}'),
          trailing: Icon(failed ? Icons.refresh_rounded : Icons.open_in_new_rounded),
          onTap: () async {
            if (failed) {
              setState(() {
                link.text = item['url'] as String? ?? '';
                quality = item['quality'] as String? ?? 'best';
                selected = 0;
              });
              _message('Revisa el enlace y pulsa Descargar para reintentar.');
              return;
            }
            final opened = await channel.invokeMethod<bool>('open', {'uri': item['uri']});
            if (mounted && opened != true) _message('No se pudo abrir el archivo. Es posible que se haya movido o eliminado.');
          },
        );
      },
    );
  }

  Widget _inicio() {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(15)),
            child: const Icon(Icons.auto_awesome_rounded, color: lime, size: 23),
          ),
          const SizedBox(width: 12),
          Text('Luciernagas', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: ink)),
        ]),
        const SizedBox(height: 48),
        Text('Guarda lo que\nquieres recordar.', style: text.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800, color: ink, height: 1.12, letterSpacing: -1,
        )),
        const SizedBox(height: 14),
        Text('Tus videos favoritos, en un solo lugar.', style: text.bodyLarge?.copyWith(color: const Color(0xFF46513A))),
        const SizedBox(height: 36),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Enlace del video', style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Pega un enlace público para comenzar.', style: text.bodyMedium?.copyWith(color: const Color(0xFF46513A))),
            const SizedBox(height: 18),
            TextField(
              controller: link,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'https://',
                prefixIcon: const Icon(Icons.link_rounded),
                suffixIcon: IconButton(onPressed: pasteLink, tooltip: 'Pegar enlace', icon: const Icon(Icons.content_paste_rounded)),
                filled: true,
                fillColor: const Color(0xFFF5F7F1),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: quality,
              decoration: const InputDecoration(labelText: 'Calidad máxima'),
              items: const [
                DropdownMenuItem(value: 'best', child: Text('Mejor disponible')),
                DropdownMenuItem(value: '720', child: Text('Hasta 720p')),
                DropdownMenuItem(value: '480', child: Text('Hasta 480p')),
              ],
              onChanged: downloading ? null : (value) => setState(() => quality = value ?? 'best'),
            ),
            const SizedBox(height: 14),
            if (downloading) ...[
              LinearProgressIndicator(value: progress > 0 ? progress / 100 : null),
              const SizedBox(height: 8),
              Text(progress > 0 ? 'Descargando ${progress.toStringAsFixed(0)} %' : 'Preparando descarga…'),
              TextButton(onPressed: () => channel.invokeMethod<void>('cancel'), child: const Text('Cancelar')),
              const SizedBox(height: 8),
            ],
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: downloading ? null : checkLink,
              style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Descargar'),
            )),
          ]),
        ),
        const SizedBox(height: 24),
        const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF46513A)),
          SizedBox(width: 10),
          Expanded(child: Text('Guarda solo contenido propio o para el que tengas permiso.', style: TextStyle(color: Color(0xFF46513A), height: 1.4))),
        ]),
      ]),
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.icon, required this.title, required this.description});
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 48, color: const Color(0xFF46513A)),
        const SizedBox(height: 20),
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF46513A), height: 1.5)),
      ]),
    ));
  }
}
