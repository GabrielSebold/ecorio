import 'package:flutter/material.dart';

import 'collection_map.dart';
import 'ecorio_repository.dart';
import 'interest_store.dart';
import 'models.dart';

const green = Color(0xFF17634A);

class EcoRioApp extends StatelessWidget {
  const EcoRioApp({super.key, this.repository, this.interestStore});

  final EcoRioRepository? repository;
  final InterestStore? interestStore;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'EcoRio',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: green),
      scaffoldBackgroundColor: const Color(0xFFF5F7F2),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF5F7F2),
        foregroundColor: green,
      ),
      cardTheme: const CardThemeData(elevation: 0, color: Colors.white),
    ),
    home: EcoHome(repository: repository, interestStore: interestStore),
  );
}

class EcoHome extends StatefulWidget {
  const EcoHome({super.key, this.repository, this.interestStore});

  final EcoRioRepository? repository;
  final InterestStore? interestStore;

  @override
  State<EcoHome> createState() => _EcoHomeState();
}

class _EcoHomeState extends State<EcoHome> {
  int tab = 0, selectedPoint = 0;
  String query = '', category = 'Todos';
  final interests = <int>{};
  late final EcoRioRepository repository;
  late final InterestStore interestStore;
  EcoRioCatalog? catalog;
  bool loadingCatalog = true;
  bool loadingInterests = true, savingInterests = false;
  String? catalogError;
  String? storageError;
  final search = TextEditingController();

  List<MaterialGuide> get materials => catalog?.materials ?? const [];
  List<CollectionPoint> get points => catalog?.points ?? const [];
  List<Campaign> get campaigns => catalog?.campaigns ?? const [];

  @override
  void initState() {
    super.initState();
    repository = widget.repository ?? MemoryEcoRioRepository();
    interestStore = widget.interestStore ?? LocalInterestStore();
    loadCatalog();
    loadInterests();
  }

  Future<void> loadCatalog() async {
    setState(() {
      loadingCatalog = true;
      catalogError = null;
    });
    try {
      final loaded = await repository.loadCatalog();
      if (!mounted) return;
      setState(() {
        catalog = loaded;
        if (selectedPoint >= loaded.points.length) selectedPoint = 0;
        loadingCatalog = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loadingCatalog = false;
        catalogError =
            'Não foi possível carregar os dados locais. Tente novamente.';
      });
    }
  }

  Future<void> loadInterests() async {
    setState(() {
      loadingInterests = true;
      storageError = null;
    });
    try {
      final saved = await interestStore.load();
      if (!mounted) return;
      setState(() {
        interests
          ..clear()
          ..addAll(saved);
        loadingInterests = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loadingInterests = false;
        storageError = 'Não foi possível ler seus interesses. Tente novamente.';
      });
    }
  }

  Future<void> toggleInterest(int id) async {
    final next = {...interests};
    if (!next.add(id)) next.remove(id);
    setState(() => savingInterests = true);
    try {
      await interestStore.save(next);
      if (!mounted) return;
      setState(() {
        interests
          ..clear()
          ..addAll(next);
        savingInterests = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => savingInterests = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível salvar. Seu interesse não foi alterado. Tente novamente.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  MaterialGuide? materialByName(String name) {
    for (final material in materials) {
      if (material.name == name) return material;
    }
    return null;
  }

  List<CollectionPoint> filteredPoints() {
    if (category == 'Todos') return points;
    final material = materialByName(category);
    if (material == null) return const [];
    return points
        .where((point) => point.acceptsMaterial(material.id))
        .toList();
  }

  Widget heading(String eyebrow, String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow.toUpperCase(),
        style: const TextStyle(
          color: green,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          fontSize: 11,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        title,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          height: 1.12,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        subtitle,
        style: const TextStyle(color: Color(0xFF5E6B61), height: 1.5),
      ),
      const SizedBox(height: 24),
    ],
  );

  Widget notice(String text) => Container(
    padding: const EdgeInsets.all(12),
    margin: const EdgeInsets.only(bottom: 18),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF2D6),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
      ],
    ),
  );

  void openGuide(MaterialGuide item) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(item.icon, color: green, size: 42),
              const SizedBox(height: 16),
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(item.examples),
              const Divider(height: 32),
              Text(
                item.guidance,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                'Conteúdo inicial para validação com a comunidade e o serviço local de coleta.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    category = item.name;
                    selectedPoint = 0;
                    tab = 2;
                  });
                },
                child: const Text('Consultar pontos de demonstração'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget home() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading(
        'Rio do Sul · SC',
        'Pequenas atitudes.\nUm rio de mudanças.',
        'Seu guia para aprender, separar e encontrar o destino dos resíduos.',
      ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.eco_outlined, color: Color(0xFFD6EAA8), size: 40),
            const SizedBox(height: 18),
            const Text(
              'Qual material você\nquer descartar?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Comece pelo guia de materiais.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            FilledButton.tonal(
              onPressed: () => setState(() => tab = 1),
              child: const Text('Explorar o guia  →'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      const Text(
        'Descarte com informação',
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: const Icon(
            Icons.location_on_outlined,
            color: green,
            size: 32,
          ),
          title: const Text('Pontos de coleta'),
          subtitle: const Text('Explore o fluxo de consulta'),
          trailing: const Icon(Icons.arrow_forward),
          onTap: () => setState(() => tab = 2),
        ),
      ),
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: const Icon(Icons.event_outlined, color: green, size: 32),
          title: const Text('Campanhas da comunidade'),
          subtitle: const Text('Conheça a agenda demonstrativa'),
          trailing: const Icon(Icons.arrow_forward),
          onTap: () => setState(() => tab = 3),
        ),
      ),
      const SizedBox(height: 20),
      notice(
        'Protótipo acadêmico · Entrega final. Pontos e campanhas são fictícios. Não utilize esses dados para deslocamentos.',
      ),
    ],
  );

  Widget guide() {
    final filtered = materials
        .where(
          (g) => '${g.name} ${g.examples}'.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(
          'Aprender para transformar',
          'Guia de materiais',
          'Encontre um material e consulte a orientação inicial.',
        ),
        TextField(
          controller: search,
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(
            hintText: 'Buscar papel, garrafas, pilhas…',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '${filtered.length} categorias encontradas',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Nenhum material encontrado. Tente outro termo.'),
          ),
        ...filtered.map(
          (g) => Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE8F1DE),
                child: Icon(g.icon, color: green),
              ),
              title: Text(
                g.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(g.examples),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openGuide(g),
            ),
          ),
        ),
      ],
    );
  }

  Widget pointsTab() {
    final available = filteredPoints();
    final safeIndex = available.isEmpty
        ? 0
        : selectedPoint.clamp(0, available.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(
          'Encontre um destino',
          'Pontos de coleta',
          'Primeira versão da consulta por tipo de material.',
        ),
        notice(
          'Mapa real de Rio do Sul. Os marcadores são exemplos fictícios, sem serviço de coleta confirmado. Não se desloque até esses locais.',
        ),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: const InputDecoration(
            labelText: 'Filtrar material',
            border: OutlineInputBorder(),
          ),
          items: [
            'Todos',
            ...materials.map((g) => g.name),
          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() {
            category = v!;
            selectedPoint = 0;
          }),
        ),
        const SizedBox(height: 20),
        if (available.isNotEmpty) ...[
          CollectionMap(
            points: available,
            selectedPoint: safeIndex,
            onSelectPoint: (value) => setState(() => selectedPoint = value),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EXEMPLO FICTÍCIO',
                    style: TextStyle(
                      color: green,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    available[safeIndex].name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Materiais: ${available[safeIndex].materialsLabel}.\n${available[safeIndex].addressHours}',
                    style: const TextStyle(height: 1.7),
                  ),
                  const SizedBox(height: 12),
                  Text(available[safeIndex].note),
                ],
              ),
            ),
          ),
        ] else
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Nenhum ponto cadastrado para este material nesta demonstração. Consulte a plataforma Penso, Logo Destino: pld.ima.sc.gov.br.',
            ),
          ),
      ],
    );
  }

  Widget campaignsTab() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading(
        'Juntos pela cidade',
        'Campanhas',
        'Uma agenda para aproximar a comunidade da reciclagem.',
      ),
      notice(
        'Campanhas fictícias, sem data ou local confirmados. Seus interesses ficam salvos neste dispositivo. Não há envio de notificações. Ao limpar os dados do aplicativo ou navegador, as seleções são apagadas.',
      ),
      if (loadingInterests) const LinearProgressIndicator(),
      if (storageError != null) ...[
        notice(storageError!),
        TextButton(
          onPressed: loadInterests,
          child: const Text('Tentar novamente'),
        ),
      ],
      for (final campaign in campaigns)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.event_outlined, color: green),
                    SizedBox(width: 8),
                    Text(
                      'DEMONSTRAÇÃO',
                      style: TextStyle(
                        color: green,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  campaign.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(campaign.description),
                const SizedBox(height: 12),
                Text(
                  campaign.scheduleLabel,
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed:
                      loadingInterests ||
                          savingInterests ||
                          storageError != null
                      ? null
                      : () => toggleInterest(campaign.id),
                  icon: Icon(
                    interests.contains(campaign.id)
                        ? Icons.check
                        : Icons.bookmark_border,
                  ),
                  label: Text(
                    interests.contains(campaign.id)
                        ? 'Interesse salvo neste dispositivo'
                        : 'Tenho interesse',
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget bodyContent() {
    if (loadingCatalog) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (catalogError != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            notice(catalogError!),
            TextButton(
              onPressed: loadCatalog,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    return [home, guide, pointsTab, campaignsTab][tab]();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(
        children: [
          Icon(Icons.eco),
          SizedBox(width: 8),
          Text('EcoRio', style: TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 18),
          child: Center(
            child: Text(
              'PROTÓTIPO FINAL',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    ),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          key: ValueKey(tab),
          padding: const EdgeInsets.all(22),
          child: bodyContent(),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Início'),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Guia',
        ),
        NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Pontos'),
        NavigationDestination(
          icon: Icon(Icons.event_outlined),
          label: 'Campanhas',
        ),
      ],
    ),
  );
}
