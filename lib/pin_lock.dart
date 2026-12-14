import 'package:flutter/material.dart';

/// Экран блокировки: просит PIN при запуске, если он задан.
class PinLockScreen extends StatefulWidget {
  final String pin;
  final VoidCallback onUnlocked;
  const PinLockScreen({super.key, required this.pin, required this.onUnlocked});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _entered = '';
  bool _error = false;

  void _tap(String d) {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += d;
      _error = false;
    });
    if (_entered.length == 4) {
      if (_entered == widget.pin) {
        widget.onUnlocked();
      } else {
        setState(() => _error = true);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) setState(() { _entered = ''; _error = false; });
        });
      }
    }
  }

  Widget _key(String label, {IconData? icon, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(40),
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFF16161A),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Center(
            child: icon != null
                ? Icon(icon, color: Colors.white)
                : Text(label, style: const TextStyle(fontSize: 24, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, color: Color(0xFF9D4EDD), size: 48),
            const SizedBox(height: 16),
            Text(
              _error ? 'Неверный PIN' : 'Введите PIN',
              style: TextStyle(
                color: _error ? Colors.redAccent : Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < 4; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _entered.length
                          ? const Color(0xFF9D4EDD)
                          : Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: _error ? Colors.redAccent : const Color(0xFF9D4EDD),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 40),
            for (final row in [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: row
                    .map((d) => _key(d, onTap: () => _tap(d)))
                    .toList(),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 80),
                _key('0', onTap: () => _tap('0')),
                _key('', icon: Icons.backspace_outlined, onTap: () {
                  if (_entered.isNotEmpty) {
                    setState(() => _entered = _entered.substring(0, _entered.length - 1));
                  }
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Диалог установки PIN: ввод → подтверждение. Возвращает PIN или null.
Future<String?> showPinSetup(BuildContext context) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const _PinSetupDialog(),
  );
}

class _PinSetupDialog extends StatefulWidget {
  const _PinSetupDialog();

  @override
  State<_PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<_PinSetupDialog> {
  String _first = '';
  String _entered = '';
  bool _confirmPhase = false;
  bool _error = false;

  String get _current => _confirmPhase ? _entered : _first;

  void _tap(String d) {
    if (_current.length >= 4) return;
    setState(() {
      if (_confirmPhase) {
        _entered += d;
      } else {
        _first += d;
      }
      _error = false;
    });
    if (_current.length == 4) {
      if (!_confirmPhase) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() { _confirmPhase = true; _entered = ''; });
        });
      } else {
        if (_entered == _first) {
          Navigator.pop(context, _first);
        } else {
          setState(() => _error = true);
          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) setState(() {
              _first = '';
              _entered = '';
              _confirmPhase = false;
              _error = false;
            });
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = _current;
    return AlertDialog(
      backgroundColor: const Color(0xFF16161A),
      title: Text(_confirmPhase ? 'Повторите PIN' : 'Придумайте PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _error ? 'PIN не совпадает, начните заново' : '4 цифры',
            style: TextStyle(
              color: _error ? Colors.redAccent : Colors.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 4; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < shown.length
                        ? const Color(0xFF9D4EDD)
                        : Colors.white.withValues(alpha: 0.15),
                    border: Border.all(
                      color: _error ? Colors.redAccent : const Color(0xFF9D4EDD),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          for (final row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row
                  .map((d) => Padding(
                padding: const EdgeInsets.all(4),
                child: InkWell(
                  onTap: () => _tap(d),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F0F13),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Center(
                      child: Text(d,
                          style: const TextStyle(fontSize: 20, color: Colors.white)),
                    ),
                  ),
                ),
              ))
                  .toList(),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 60),
              Padding(
                padding: const EdgeInsets.all(4),
                child: InkWell(
                  onTap: () => _tap('0'),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F0F13),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: const Center(
                      child: Text('0',
                          style: TextStyle(fontSize: 20, color: Colors.white)),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.backspace_outlined, color: Colors.grey),
                onPressed: () {
                  if (_current.isNotEmpty) {
                    setState(() {
                      if (_confirmPhase) {
                        _entered = _entered.substring(0, _entered.length - 1);
                      } else {
                        _first = _first.substring(0, _first.length - 1);
                      }
                    });
                  }
                },
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Отмена', style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }
}