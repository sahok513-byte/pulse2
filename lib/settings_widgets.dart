import 'package:flutter/material.dart';

Widget settingsSectionTitle(String title) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: Color(0xFFC77DFF),
          fontWeight: FontWeight.bold,
        ),
      ),
    );

class SettingsSlider extends StatelessWidget {
  final String title;
  final String valueLabel;
  final IconData icon;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const SettingsSlider({
    super.key,
    required this.title,
    required this.valueLabel,
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 15)),
              ),
              Text(
                valueLabel,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFC77DFF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF9D4EDD),
              thumbColor: const Color(0xFFC77DFF),
              inactiveTrackColor: Colors.white12,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
