import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, String> item;
  const DetailScreen({Key? key, required this.item}) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.item['type'] == 'video') {
      _controller = VideoPlayerController.network(widget.item['videoUrl']!)
        ..initialize().then((_) {
          setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item['title']!)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: widget.item['type'] == 'video'
            ? _controller != null && _controller!.value.isInitialized
            ? Column(
          children: [
            AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!)),
            IconButton(
              icon: Icon(_controller!.value.isPlaying
                  ? Icons.pause
                  : Icons.play_arrow),
              onPressed: () {
                setState(() {
                  _controller!.value.isPlaying
                      ? _controller!.pause()
                      : _controller!.play();
                });
              },
            ),
            Text(widget.item['desc']!)
          ],
        )
            : const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(widget.item['image']!),
              const SizedBox(height: 10),
              Text(widget.item['desc']!,
                  style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
