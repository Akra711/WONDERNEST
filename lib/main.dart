import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WondeNestApp());
}

class WondeNestApp extends StatelessWidget {
  const WondeNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WONDENEST',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B5BDB)),
        useMaterial3: true,
      ),
      home: const StoriesHomeScreen(),
    );
  }
}

class StoriesHomeScreen extends StatefulWidget {
  const StoriesHomeScreen({super.key});

  @override
  State<StoriesHomeScreen> createState() => _StoriesHomeScreenState();
}

class _StoriesHomeScreenState extends State<StoriesHomeScreen> {
  late Future<List>> _storiesFuture;

  @override
  void initState() {
    super.initState();
    _storiesFuture = _loadStories();
  }

  Future<List>> _loadStories() async {
    try {
      final raw = await rootBundle.loadString('assets/stories.json');
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.cast>();
      }
      if (decoded is Map && decoded['stories'] is List) {
        return (decoded['stories'] as List).cast>();
      }
    } catch (_) {}
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WONDENEST')),
      body: FutureBuilder<List>>(
        future: _storiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final stories = snapshot.data ?? [];
          if (stories.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/svg/story_001.svg',
                    width: 120,
                    height: 120,
                    placeholderBuilder: (_) => const Icon(Icons.auto_stories, size: 72),
                  ),
                  const SizedBox(height: 16),
                  const Text('WONDENEST - Offline Kids Stories'),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: stories.length,
            itemBuilder: (context, index) {
              final item = stories[index];
              final title = (item['title'] ?? 'Story ${index + 1}').toString();
              final svgFile = (item['svg'] ?? '').toString();
              return ListTile(
                leading: svgFile.isNotEmpty
                    ? SvgPicture.asset(
                        'assets/svg/$svgFile',
                        width: 40,
                        height: 40,
                        placeholderBuilder: (_) => const Icon(Icons.image),
                      )
                    : const Icon(Icons.book),
                title: Text(title),
              );
            },
          );
        },
      ),
    );
  }
}
