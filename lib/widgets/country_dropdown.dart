import 'package:flutter/material.dart';

class CountryDropdown extends StatefulWidget {
  const CountryDropdown({super.key});

  @override
  State<CountryDropdown> createState() => _CountryDropdownState();
}

class _CountryDropdownState extends State<CountryDropdown> {
  String selected = "Negara";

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
            DropdownMenuItem(value: "Negara", child: Text("Negara")),
            DropdownMenuItem(value: "US", child: Text("United States")),
            DropdownMenuItem(value: "JP", child: Text("Jepang")),
            DropdownMenuItem(value: "KR", child: Text("Korea")),
            DropdownMenuItem(value: "ID", child: Text("Indonesia")),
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
