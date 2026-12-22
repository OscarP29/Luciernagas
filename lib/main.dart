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
      home: const WelcomeScreen(),
    );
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
                const Text('Esta versión es una vista previa: las descargas aún están en desarrollo.',
                    style: TextStyle(color: Color(0xFF46513A), height: 1.5)),
                const SizedBox(height: 32),
                SizedBox(width: double.infinity, child: FilledButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
                  ),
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
  final link = TextEditingController();
  int selected = 0;

  @override
  void dispose() {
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

  void checkLink() {
    final uri = Uri.tryParse(link.text.trim());
    final valid = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(valid
          ? 'Las descargas aún están en desarrollo.'
          : 'Introduce un enlace válido que empiece por http o https.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pages = [
      _inicio(),
      const _InfoPage(
        icon: Icons.history_rounded,
        title: 'Tu historial',
        description: 'Aquí encontrarás tus descargas cuando estén disponibles.',
      ),
      const _InfoPage(
        icon: Icons.tune_rounded,
        title: 'Ajustes',
        description: 'Las opciones de la aplicación llegarán pronto.',
      ),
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
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: checkLink,
              style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Continuar'),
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
