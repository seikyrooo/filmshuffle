import 'package:flutter/material.dart';

class GenreDropdown extends StatefulWidget {
  const GenreDropdown({super.key});

  @override
  State<GenreDropdown> createState() => _GenreDropdownState();
}

class _GenreDropdownState extends State<GenreDropdown> {
  String selected = "Pilih Genre";

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton(
          dropdownColor: const Color(0xFF1A1D24),
          value: selected,
          items: const [
            DropdownMenuItem(value: "Pilih Genre", child: Text("Pilih Genre")),
            DropdownMenuItem(value: "Action", child: Text("Action")),
            DropdownMenuItem(value: "Comedy", child: Text("Comedy")),
            DropdownMenuItem(value: "Horror", child: Text("Horror")),
            DropdownMenuItem(value: "Romance", child: Text("Romance")),
          ],
          onChanged: (value) {
            setState(() => selected = value!);
          },
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
