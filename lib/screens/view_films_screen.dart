import 'package:flutter/material.dart';
import 'package:ratemymovie_app/services/api_service.dart';

class ViewFilmsScreen extends StatefulWidget {
  const ViewFilmsScreen({super.key});

  @override
  State<ViewFilmsScreen> createState() => _ViewFilmsScreenState();
}

class _ViewFilmsScreenState extends State<ViewFilmsScreen> {
  late Future<List<dynamic>> _filmsFuture;

  @override
  void initState() {
    super.initState();
    _filmsFuture = ApiService.getFilms();
  }

  void _showEditDialog(String filmId, String filmName, int currentRating) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        int? updatedRating = currentRating;
        
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('Edit Rating for "$filmName"', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
                ),
                Positioned(
                  top: -12,
                  right: -12,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            content: DropdownButton<int>(
              value: updatedRating,
              isExpanded: true,
              items: List.generate(5, (i) => i + 1).map((rating) {
                return DropdownMenuItem(
                  value: rating,
                  child: Text(
                      '$rating Star${rating > 1 ? 's' : ''}  ' + '★' * rating),
                );
              }).toList(),
              onChanged: (value) {
                setDialogState(() {
                  updatedRating = value;
                });
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6D63EA),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      if (updatedRating == null) return;

                      String? error;
                      try {
                        // This is the API call that might fail.
                        error = await ApiService.updateFilm(filmId, updatedRating!);
                      } catch (e) {
                        // Catch any other errors, like network failures.
                        error = "Failed to connect to the server.";
                      }
                      
                      // Pop the dialog and pass back the result.
                      if (context.mounted) {
                        Navigator.pop(context, {'error': error});
                      }
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ),
            ],
          );
        });
      },
    );

    // This code now runs AFTER the dialog is closed.
    if (result != null) {
      final error = result['error'];
      if (error == null) {
        // SUCCESS: Show green message and refresh the list.
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Film updated successfully!'),
          backgroundColor: Colors.green,
        ));
        setState(() {
          _filmsFuture = ApiService.getFilms();
        });
      } else {
        // ERROR: Show the red error message from the server or the catch block.
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(error),
          backgroundColor: Colors.redAccent,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Films'),
        backgroundColor: const Color(0xFF667EEA),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _filmsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No films found.'));
          }

          final films = snapshot.data!;
          return ListView.builder(
            itemCount: films.length,
            itemBuilder: (context, index) {
              final film = films[index];
              final rating = film['rating'] as int;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 3,
                child: ListTile(
                  title: Text(film['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '★' * rating + '☆' * (5 - rating),
                        style: const TextStyle(color: Colors.amber, fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.grey),
                        onPressed: () => _showEditDialog(film['_id'], film['name'], rating),
                        tooltip: 'Edit Rating',
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}