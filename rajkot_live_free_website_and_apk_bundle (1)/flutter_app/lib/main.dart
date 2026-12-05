import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const RajkotNewsApp());

const feedUrl = 'https://gujaratpost.in/rss/rajkot.xml';
const sourceName = 'Gujarat Post';
const maroon = Color(0xFF8E2430);

class NewsItem {
  final String title, description, link, date;
  NewsItem(this.title, this.description, this.link, this.date);
}

class RajkotNewsApp extends StatelessWidget {
  const RajkotNewsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Rajkot Live',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: maroon),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF7F7F8),
      appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black),
    ),
    home: const NewsHome(),
  );
}

class NewsHome extends StatefulWidget {
  const NewsHome({super.key});
  @override
  State<NewsHome> createState() => _NewsHomeState();
}

class _NewsHomeState extends State<NewsHome> {
  List<NewsItem> items = [];
  Set<String> saved = {};
  bool loading = true;
  String? error;
  int tab = 0;
  String filter = 'બધા';

  @override
  void initState() {
    super.initState();
    loadSaved();
    fetchNews();
  }

  Future<void> loadSaved() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => saved = (p.getStringList('saved') ?? []).toSet());
  }

  Future<void> toggleSaved(NewsItem item) async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      if (!saved.add(item.link)) saved.remove(item.link);
    });
    await p.setStringList('saved', saved.toList());
  }

  Future<void> fetchNews() async {
    setState(() { loading = true; error = null; });
    try {
      final response = await http.get(Uri.parse(feedUrl), headers: {'User-Agent': 'RajkotLiveNews/1.0'});
      if (response.statusCode != 200) throw Exception('News feed returned ${response.statusCode}');
      final doc = XmlDocument.parse(response.body);
      final parsed = doc.findAllElements('item').map((e) {
        String value(String tag) { final nodes = e.findElements(tag); return nodes.isEmpty ? '' : nodes.first.innerText.trim(); }
        return NewsItem(value('title'), value('description'), value('link'), value('pubDate'));
      }).where((n) => n.title.isNotEmpty && n.link.startsWith('http')).toList();
      if (mounted) setState(() { items = parsed; loading = false; });
    } catch (e) {
      if (mounted) setState(() { error = 'સમાચાર લોડ થઈ શક્યા નથી. ઇન્ટરનેટ તપાસો અને ફરી પ્રયાસ કરો.'; loading = false; });
    }
  }

  List<NewsItem> get visibleItems => tab == 2 ? items.where((n) => saved.contains(n.link)).toList() : items;

  @override
  Widget build(BuildContext context) {
    final titles = ['રાજકોટ લાઈવ', 'શ્રેણીઓ', 'સેવ કરેલા', 'વિશે'];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: maroon, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.location_city, color: Colors.white)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titles[tab], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
            const Text('તમારા શહેરના તાજા અપડેટ્સ', style: TextStyle(fontSize: 11, color: Colors.black54)),
          ]),
        ]),
        actions: [IconButton(onPressed: fetchNews, icon: const Icon(Icons.refresh), tooltip: 'Refresh')],
      ),
      body: tab == 1 ? categories() : tab == 3 ? about() : newsList(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.newspaper_outlined), selectedIcon: Icon(Icons.newspaper), label: 'સમાચાર'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'શ્રેણીઓ'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'સેવ'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'વિશે'),
        ],
      ),
    );
  }

  Widget newsList() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
        const SizedBox(height: 12), Text(error!, textAlign: TextAlign.center),
        const SizedBox(height: 12), FilledButton(onPressed: fetchNews, child: const Text('ફરી પ્રયાસ કરો')),
      ],
    )));
    final list = visibleItems;
    if (list.isEmpty) return const Center(child: Text('હજુ કોઈ સમાચાર નથી.'));
    return RefreshIndicator(onRefresh: fetchNews, child: ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: maroon, borderRadius: BorderRadius.circular(18)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('નમસ્તે રાજકોટ 👋', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('શહેરની ખબર, એક જ જગ્યાએ.', style: TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          const Expanded(child: Text('તાજા સમાચાર', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          Text('${list.length} અપડેટ્સ', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        ...list.map(newsCard),
        const Padding(padding: EdgeInsets.only(top: 14), child: Text(
          'સમાચારના મૂળ પ્રકાશક: Gujarat Post. સંપૂર્ણ સમાચાર અને સુધારાઓ માટે મૂળ લિંક ખોલો.',
          style: TextStyle(fontSize: 11, color: Colors.black54), textAlign: TextAlign.center,
        )),
      ],
    ));
  }

  Widget newsCard(NewsItem item) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFFEAEAEA))),
    child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: maroon.withOpacity(.09), borderRadius: BorderRadius.circular(20)),
          child: const Text('રાજકોટ', style: TextStyle(color: maroon, fontSize: 11, fontWeight: FontWeight.bold))),
        const Spacer(),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => toggleSaved(item),
          icon: Icon(saved.contains(item.link) ? Icons.bookmark : Icons.bookmark_border, color: maroon),
        ),
      ]),
      Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.35)),
      if (item.description.isNotEmpty) ...[
        const SizedBox(height: 7),
        Text(item.description.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
          maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, height: 1.35)),
      ],
      const SizedBox(height: 9),
      Row(children: [
        const Icon(Icons.article_outlined, size: 14, color: Colors.black45),
        const SizedBox(width: 4),
        const Text(sourceName, style: TextStyle(fontSize: 11, color: Colors.black54)),
        const Spacer(),
        TextButton(onPressed: () => openStory(item), child: const Text('વધુ વાંચો')),
        IconButton(onPressed: () => Share.share('${item.title}\n${item.link}'), icon: const Icon(Icons.share_outlined, size: 19)),
      ]),
    ])),
  );

  Future<void> openStory(NewsItem item) async {
    final uri = Uri.tryParse(item.link);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget categories() {
    final cats = [
      ['🏙️', 'શહેરના સમાચાર', 'રાજકોટના સ્થાનિક સમાચાર અને નાગરિક અપડેટ્સ'],
      ['🚦', 'ટ્રાફિક અને રસ્તા', 'ટ્રાફિક, રસ્તા બંધ અને જાહેર પરિવહન'],
      ['🏛️', 'મ્યુનિસિપલ અપડેટ્સ', 'મહાનગરપાલિકા અને જાહેર સેવાઓ'],
      ['🎓', 'શિક્ષણ અને નોકરી', 'શાળા, કોલેજ, પરીક્ષા અને રોજગાર'],
      ['⚽', 'રમતગમત', 'સ્થાનિક અને રાજ્યની રમતગમત'],
      ['🎭', 'ઇવેન્ટ્સ', 'શહેરના કાર્યક્રમો અને સમુદાય સમાચાર'],
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('તમને શું જાણવું છે?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      const SizedBox(height: 10),
      ...cats.map((c) => Card(elevation: 0, child: ListTile(
        leading: Text(c[0], style: const TextStyle(fontSize: 25)),
        title: Text(c[1], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(c[2]),
        trailing: const Icon(Icons.arrow_forward_ios, size: 15),
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('આ વિભાગમાં વધુ સ્થાનિક સ્ત્રોત ઉમેરવાના બાકી છે.'),
        )),
      ))),
    ]);
  }

  Widget about() => ListView(padding: const EdgeInsets.all(20), children: [
    const Icon(Icons.location_city, size: 60, color: maroon),
    const SizedBox(height: 10),
    const Text('Rajkot Live', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const Text('રાજકોટ શહેર માટેનું સ્થાનિક સમાચાર રીડર', textAlign: TextAlign.center),
    const SizedBox(height: 20),
    const Text('આ એપ જાહેર RSS ફીડમાંથી સમાચારના શીર્ષક અને ટૂંકા વર્ણન બતાવે છે. સંપૂર્ણ લેખ માટે મૂળ પ્રકાશકની વેબસાઇટ ખોલો. સમાચારની ચોકસાઈ, ઉપલબ્ધતા અને પ્રકાશન માટે મૂળ પ્રકાશક જવાબદાર છે.'),
    const SizedBox(height: 12),
    const Text('સ્ત્રોત: Gujarat Post (RSS)', style: TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('ગોપનીયતા: આ પ્રારંભિક આવૃત્તિમાં એકાઉન્ટ અથવા લોકેશન જરૂરી નથી. સેવ કરેલા લેખો તમારા ફોનમાં જ સંગ્રહાય છે.'),
    const SizedBox(height: 12),
    OutlinedButton.icon(onPressed: () => launchUrl(Uri.parse('https://gujaratpost.in/rss'), mode: LaunchMode.externalApplication),
      icon: const Icon(Icons.open_in_new), label: const Text('સમાચાર સ્ત્રોત જુઓ')),
  ]);
}
