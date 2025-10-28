import 'package:flutter/material.dart';
import '../main.dart' show songs;
import '../main.dart';
import 'equlizer.dart';

class NowPlayingScreen extends StatefulWidget {
  final Map<String, dynamic>? song;

  const NowPlayingScreen({this.song, Key? key}) : super(key: key);

  @override
  _NowPlayingScreenState createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _isPlaying = false;
  double _sliderValue = 0.0;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  int _currentSongIndex = 0;

  @override
  void initState() {
    super.initState();
    _setupAudio();
    _listenToPositionChanges();
  }

  void _setupAudio() {
    if (widget.song != null) {
      _currentSongIndex = songs.indexWhere((s) => s['id'] == widget.song!['id']);
      if (_currentSongIndex == -1) _currentSongIndex = 0;
    }
    _playCurrentSong();
  }

  void _listenToPositionChanges() {
    MusicService.positionStream.listen((position) {
      setState(() {
        _currentPosition = position;
        if (_totalDuration.inMilliseconds > 0) {
          _sliderValue = position.inMilliseconds / _totalDuration.inMilliseconds;
        }
      });
    });

    MusicService.durationStream.listen((duration) {
      setState(() {
        _totalDuration = duration;
      });
    });
  }

  void _playCurrentSong() async {
    try {
      await MusicService.playNetwork(songs[_currentSongIndex]['url']);
      setState(() {
        _isPlaying = true;
      });
    } catch (e) {
      print('Error playing song: $e');
    }
  }

  void _playPause() async {
    if (_isPlaying) {
      await MusicService.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      await MusicService.playNetwork(songs[_currentSongIndex]['url']);
      setState(() {
        _isPlaying = true;
      });
    }
  }

  void _playNext() {
    setState(() {
      _currentSongIndex = (_currentSongIndex + 1) % songs.length;
    });
    _playCurrentSong();
  }

  void _playPrevious() {
    setState(() {
      _currentSongIndex = (_currentSongIndex - 1) % songs.length;
      if (_currentSongIndex < 0) _currentSongIndex = songs.length - 1;
    });
    _playCurrentSong();
  }

  void _onSliderChanged(double value) async {
    setState(() {
      _sliderValue = value;
    });
    final newPosition = Duration(milliseconds: (value * _totalDuration.inMilliseconds).round());
    await MusicService.seek(newPosition);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = songs[_currentSongIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Now Playing'),
        actions: [
          IconButton(
            icon: Icon(Icons.graphic_eq),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EqualizerScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(currentSong['image'] ?? Icons.music_note,
                      size: 200, color: Colors.blue),
                  SizedBox(height: 30),
                  Text(currentSong['title'],
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  SizedBox(height: 10),
                  Text(currentSong['artist'] ?? 'Unknown Artist',
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Slider(
                  value: _sliderValue,
                  onChanged: _onSliderChanged,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(_currentPosition)),
                    Text(_formatDuration(_totalDuration)),
                  ],
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: Icon(Icons.skip_previous, size: 40),
                      onPressed: _playPrevious,
                    ),
                    IconButton(
                      icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 50),
                      onPressed: _playPause,
                    ),
                    IconButton(
                      icon: Icon(Icons.skip_next, size: 40),
                      onPressed: _playNext,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    MusicService.stop();
    super.dispose();
  }
}