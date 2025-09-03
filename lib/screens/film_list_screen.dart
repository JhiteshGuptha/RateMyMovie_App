import 'package:flutter/material.dart';
import 'package:ratemymovie_app/screens/view_films_screen.dart';
import 'package:ratemymovie_app/services/api_service.dart';
import 'package:ratemymovie_app/widgets/gradient_button.dart';

class FilmListScreen extends StatefulWidget {
  const FilmListScreen({super.key});

  @override
  _FilmListScreenState createState() => _FilmListScreenState();
}

class _FilmListScreenState extends State<FilmListScreen> {
  final _usernameController = TextEditingController();
  final _filmTitleController = TextEditingController();
  int? _selectedRating;

  void _login() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      _showSnackBar("Username is empty", isError: true);
      return;
    }
    
    final error = await ApiService.login(username);
    if (error == null) {
      _showSnackBar("Login successful!");
      _usernameController.clear();
      FocusScope.of(context).unfocus(); // Dismiss keyboard
    } else {
      _showSnackBar(error, isError: true);
    }
  }

  void _addFilm() async {
    final title = _filmTitleController.text.trim();

    if (title.isEmpty) {
      _showSnackBar("Title is empty", isError: true);
      return;
    }
    if (_selectedRating == null) {
      _showSnackBar("Rating is empty", isError: true);
      return;
    }

    final error = await ApiService.createFilm(title, _selectedRating!);
    if (error == null) {
      _showSnackBar("Film '$title' added!");
      _filmTitleController.clear();
      setState(() {
        _selectedRating = null;
      });
      FocusScope.of(context).unfocus(); // Dismiss keyboard
    } else {
      _showSnackBar(error, isError: true);
    }
  }

  void _showFilms() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ViewFilmsScreen()),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
    ));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _filmTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    '🎥 Review.io',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 10.0,
                          color: Colors.black26,
                          offset: Offset(2.0, 2.0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                  _buildInputCard(
                    children: [
                      _buildTextField(_usernameController, "Enter Username"),
                      const SizedBox(height: 16),
                      GradientButton(text: "Login", onPressed: _login),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildInputCard(
                    children: [
                      _buildTextField(_filmTitleController, "Enter Film Title"),
                      const SizedBox(height: 16),
                      _buildRatingDropdown(),
                      const SizedBox(height: 24),
                      GradientButton(text: "Add Film", onPressed: _addFilm),
                      const SizedBox(height: 12),
                      GradientButton(text: "Show Films", onPressed: _showFilms),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hintText) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      ),
    );
  }

  Widget _buildRatingDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 4.0),
          child: Text(
            'Rating (1-5 stars):',
            style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              hint: const Text('Select Rating', style: TextStyle(color: Colors.black54)),
              value: _selectedRating,
              items: List.generate(5, (index) {
                int value = index + 1;
                return DropdownMenuItem<int>(
                  value: value,
                  child: Text('$value Star${value > 1 ? 's' : ''}'),
                );
              }),
              onChanged: (newValue) {
                setState(() {
                  _selectedRating = newValue;
                });
              },
            ),
          ),
        ),
      ],
    );
  }
}