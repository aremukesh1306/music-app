import 'package:flutter/material.dart';
import 'playlist detail.dart';

class PlaylistListScreen extends StatelessWidget {
  final List<Map<String, String>> playlists = [
    {'title': 'Beginner Guitar', 'songs': '12 tutorials'},
    {'title': 'Piano Classics', 'songs': '8 tutorials'},
    {'title': 'Drum Basics', 'songs': '10 tutorials'},
    {'title': 'Vocal Warmups', 'songs': '15 tutorials'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: Icon(Icons.playlist_play, size: 40),
              title: Text(playlists[index]['title']!),
              subtitle: Text(playlists[index]['songs']!),
              trailing: Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PlaylistDetailScreen(playlist: playlists[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}