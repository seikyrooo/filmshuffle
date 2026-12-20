import 'package:flutter/material.dart';

class YearDropdown extends StatefulWidget {
  const YearDropdown({super.key});

  @override
  State<YearDropdown> createState() => _YearDropdownState();
}

class _YearDropdownState extends State<YearDropdown> {
  String selected = "Tahun";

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
          items: [
            const DropdownMenuItem(value: "Tahun", child: Text("Tahun")),
            ...List.generate(
              30,
              (i) => DropdownMenuItem(
                value: "${2025 - i}",
                child: Text("${2025 - i}"),
              ),
            )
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
