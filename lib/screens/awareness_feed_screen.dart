import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../constants.dart';
import 'detail_screen.dart';
import 'comment_screen.dart';

class AwarenessFeedScreen extends StatefulWidget {
  const AwarenessFeedScreen({Key? key}) : super(key: key);

  @override
  State<AwarenessFeedScreen> createState() => _AwarenessFeedScreenState();
}

class _AwarenessFeedScreenState extends State<AwarenessFeedScreen> {
  String searchQuery = '';
  String filter = 'All';
  final Set<int> likedItems = {};
  Map<int, List<String>> postComments = {};

  Map<int, VideoPlayerController> _videoControllers = {};
  Map<int, ChewieController> _chewieControllers = {};
  Map<int, bool> _isPlaying = {};

  final List<Map<String, String>> content = [
    {
      'type': 'article',
      'title': 'How Plastic Harms Ocean Life',
      'image': 'assets/images/article1.jpg',
      'desc': 'A deep dive into the impacts of plastic pollution on marine life.',
    },
    {
      'type': 'article',
      'title': 'Switching to Reusable Products',
      'image': 'assets/images/article2.jpg',
      'desc': 'Simple steps to replace daily plastic usage with reusable options.',
    },
    {
      'type': 'article',
      'title': 'Biodegradable Alternatives to Plastic',
      'image': 'assets/images/article3.jpg',
      'desc': 'Exploring materials that can replace harmful plastics sustainably.',
    },
    {
      'type': 'video',
      'title': 'The Journey of a Plastic Bag',
      'image': 'assets/images/video_thumb1.jpg',
      'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'desc': 'Follow a plastic bag from the store to the ocean.',
    },
    {
      'type': 'video',
      'title': 'How Recycling Works',
      'image': 'assets/images/video_thumb2.jpg',
      'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      'desc': 'An educational look at how recycling plants process waste.',
    },
    {
      'type': 'video',
      'title': 'DIY Eco-friendly Projects',
      'image': 'assets/images/video_thumb3.jpg',
      'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'desc': 'Learn fun DIY projects to reuse and recycle plastic.',
    },
  ];

  int _currentIndex = 1;

  @override
  void initState() {
    super.initState();
    _loadComments();
    _initializeVideos();
  }

  Future<void> _initializeVideos() async {
    for (int i = 0; i < content.length; i++) {
      if (content[i]['type'] == 'video') {
        final controller = VideoPlayerController.networkUrl(
          Uri.parse(content[i]['videoUrl']!), // ✅ Uri instead of String
        );
        await controller.initialize();
        _videoControllers[i] = controller;
        _chewieControllers[i] = ChewieController(
          videoPlayerController: controller,
          autoPlay: false,
          looping: false,
        );
        _isPlaying[i] = false;
      }
    }
    setState(() {});
  }


  Future<void> _loadComments() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('postComments');
    if (savedData != null) {
      setState(() {
        postComments = (jsonDecode(savedData) as Map<String, dynamic>).map(
              (key, value) => MapEntry(int.parse(key), List<String>.from(value)),
        );
      });
    }
  }

  Future<void> _saveComments() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('postComments', jsonEncode(postComments));
  }

  @override
  void dispose() {
    _videoControllers.forEach((_, controller) => controller.dispose());
    _chewieControllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredContent = content.where((item) {
      final matchSearch = item['title']!.toLowerCase().contains(searchQuery);
      final matchFilter = filter == 'All' ||
          item['type'] == filter.toLowerCase().substring(0, filter.length - 1);
      return matchSearch && matchFilter;
    }).toList();

    return Scaffold(
      backgroundColor: kPrimaryGreen,
      appBar: AppBar(
        title: const Text("Awareness Feed", style: TextStyle(color: kDarkGreen)),
        backgroundColor: kPrimaryGreen,
        elevation: 0,
        iconTheme: const IconThemeData(color: kDarkGreen),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _ecoTipCard(),
            _filterTabs(),
            _searchBar(),
            Expanded(
              child: ListView.builder(
                itemCount: filteredContent.length,
                itemBuilder: (context, index) {
                  final item = filteredContent[index];
                  final actualIndex = content.indexOf(item);
                  return _contentCard(item, actualIndex);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Navigator.pushReplacementNamed(context, '/home');
          if (index == 1) {}
          if (index == 2) Navigator.pushReplacementNamed(context, '/profile');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.eco), label: 'Awareness'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _ecoTipCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Image.asset('assets/images/plastic_bag.png', width: 70),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Eco Tip: Bring your own reusable bag when shopping.'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: ['All', 'Articles', 'Videos'].map((tab) {
          return ChoiceChip(
            label: Text(tab),
            selected: filter == tab,
            onSelected: (_) => setState(() => filter = tab),
          );
        }).toList(),
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
        onChanged: (v) => setState(() => searchQuery = v.toLowerCase()),
      ),
    );
  }

  Widget _contentCard(Map<String, String> item, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item['type'] == 'video')
            SizedBox(
              height: 200,
              child: _chewieControllers[index] != null
                  ? (_isPlaying[index] == true
                  ? Chewie(controller: _chewieControllers[index]!)
                  : Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(item['image']!, fit: BoxFit.cover),
                  Container(color: Colors.black26),
                  Center(
                    child: IconButton(
                      icon: const Icon(Icons.play_circle_fill,
                          size: 64, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          _isPlaying[index] = true;
                        });
                      },
                    ),
                  ),
                ],
              ))
                  : const Center(child: CircularProgressIndicator()),
            )
          else
            Image.asset(item['image']!,
                fit: BoxFit.cover, width: double.infinity, height: 180),
          ListTile(
            title: Text(item['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item['desc']!),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  likedItems.contains(index)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: likedItems.contains(index) ? Colors.red : null,
                ),
                onPressed: () {
                  setState(() {
                    likedItems.contains(index)
                        ? likedItems.remove(index)
                        : likedItems.add(index);
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.comment_outlined),
                onPressed: () => _showComments(index),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: () {
                  Share.share('${item['title']} - ${item['desc']}');
                },
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DetailScreen(item: item)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showComments(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return CommentScreen(
          title: content[index]['title']!,
          comments: postComments[index] ?? [],
          onCommentAdded: (comment) {
            setState(() {
              postComments.putIfAbsent(index, () => []).add(comment);
              _saveComments();
            });
          },
        );
      },
    );
  }
}
