import 'package:flutter/material.dart';

import 'nav_icons.dart';
import 'pulse_icons.dart';

class IconsGalleryScreen extends StatelessWidget {
  const IconsGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Иконки'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _sectionTitle('Pulse'),
          _grid(
            PulseIcons.all.length,
            (index) {
              final key = PulseIcons.all[index];
              return _Card(
                label: key,
                child: PulseIcon(key, size: 44),
              );
            },
          ),
          const SizedBox(height: 8),
          _sectionTitle('Навигация'),
          _grid(
            NavIcons.all.length,
            (index) {
              final key = NavIcons.all[index];
              return _Card(
                label: key,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    NavIcon(key, size: 44),
                    const SizedBox(width: 8),
                    NavIcon(key, size: 28, color: Colors.white),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFFC77DFF),
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _grid(int count, Widget Function(int) builder) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: count,
      itemBuilder: (context, index) => builder(index),
    );
  }
}

class _Card extends StatelessWidget {
  final String label;
  final Widget child;

  const _Card({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          child,
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
