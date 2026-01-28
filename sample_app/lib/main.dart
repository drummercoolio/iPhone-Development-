import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iOS Dev on Ubuntu',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('iOS Dev on Ubuntu'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                CupertinoIcons.device_phone_portrait,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Welcome to iOS Development!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'This app was developed on Ubuntu and can be built for both iOS and Android.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                'Button pressed $_counter times',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FeaturesPage()),
                  );
                },
                icon: const Icon(Icons.info_outline),
                label: const Text('View Features'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class FeaturesPage extends StatelessWidget {
  const FeaturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      FeatureItem(
        icon: CupertinoIcons.pencil,
        title: 'Write Once',
        description: 'Develop your app using Dart and Flutter on any platform.',
      ),
      FeatureItem(
        icon: CupertinoIcons.device_phone_portrait,
        title: 'Run Anywhere',
        description: 'Deploy to iOS, Android, Web, and Desktop.',
      ),
      FeatureItem(
        icon: CupertinoIcons.bolt,
        title: 'Hot Reload',
        description: 'See changes instantly without restarting the app.',
      ),
      FeatureItem(
        icon: CupertinoIcons.cloud_upload,
        title: 'CI/CD Ready',
        description: 'Build iOS apps using GitHub Actions macOS runners.',
      ),
      FeatureItem(
        icon: CupertinoIcons.checkmark_shield,
        title: 'Production Ready',
        description: 'Create production-quality apps for the App Store.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Features'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: features.length,
        itemBuilder: (context, index) {
          final feature = features[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                feature.icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                feature.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(feature.description),
            ),
          );
        },
      ),
    );
  }
}

class FeatureItem {
  final IconData icon;
  final String title;
  final String description;

  FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });
}
