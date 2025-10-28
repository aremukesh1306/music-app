import 'package:flutter/material.dart';

class FavoritesScreen extends StatelessWidget {
  final List<Map<String, String>> favorites = [
    {'title': 'Guitar Lesson 1', 'type': 'Tutorial'},
    {'title': 'Piano Scales', 'type': 'Exercise'},
    {'title': 'Drum Basics', 'type': 'Tutorial'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: favorites.isEmpty
          ? Center(child: Text('No favorites yet'))
          : ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: Icon(Icons.favorite, color: Colors.red),
              title: Text(favorites[index]['title']!),
              subtitle: Text(favorites[index]['type']!),
              trailing: Icon(Icons.play_arrow),
            ),
          );
        },
      ),
    );
  }
}