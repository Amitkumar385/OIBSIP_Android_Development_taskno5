import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const StopwatchApp());
}

class StopwatchApp extends StatelessWidget {
  const StopwatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stopwatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const StopwatchScreen(),
    );
  }
}

enum WatchState { idle, running, paused }

class LapEntry {
  final int index;
  final Duration time;
  final Duration split;

  const LapEntry({required this.index, required this.time, required this.split});
}

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  WatchState _state = WatchState.idle;
  Duration _elapsed = Duration.zero;
  Duration _lastLap = Duration.zero;
  Timer? _timer;
  final List<LapEntry> _laps = [];
  final ScrollController _scrollController = ScrollController();

  void _start() {
    _timer = Timer.periodic(const Duration(milliseconds: 10), (_) {
      setState(() => _elapsed += const Duration(milliseconds: 10));
    });
    setState(() => _state = WatchState.running);
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _state = WatchState.paused);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _elapsed = Duration.zero;
      _lastLap = Duration.zero;
      _laps.clear();
      _state = WatchState.idle;
    });
  }

  void _lap() {
    final split = _elapsed - _lastLap;
    setState(() {
      _laps.insert(0, LapEntry(index: _laps.length + 1, time: _elapsed, split: split));
      _lastLap = _elapsed;
    });
  }

  String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final millis = (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds.$millis';
  }

  Color get _dialColor {
    switch (_state) {
      case WatchState.running:
        return const Color(0xFF00695C);
      case WatchState.paused:
        return const Color(0xFFE65100);
      case WatchState.idle:
        return const Color(0xFF263238);
    }
  }

  Duration get _bestLap {
    if (_laps.isEmpty) return Duration.zero;
    return _laps.map((l) => l.split).reduce((a, b) => a < b ? a : b);
  }

  Duration get _worstLap {
    if (_laps.length < 2) return Duration.zero;
    return _laps.map((l) => l.split).reduce((a, b) => a > b ? a : b);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRunning = _state == WatchState.running;
    final isPaused = _state == WatchState.paused;
    final isIdle = _state == WatchState.idle;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Stopwatch',
          style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 260,
                  height: 260,
                  child: CircularProgressIndicator(
                    value: (_elapsed.inMilliseconds % 60000) / 60000,
                    strokeWidth: 6,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(_dialColor),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _format(_elapsed),
                      style: TextStyle(
                        color: isIdle ? Colors.white38 : Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                        fontFamily: 'monospace',
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isRunning
                          ? 'Running'
                          : isPaused
                              ? 'Paused'
                              : 'Ready',
                      style: TextStyle(
                        color: _dialColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    if (_laps.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Lap ${_laps.length + 1}  +${_format(_elapsed - _lastLap)}',
                        style: const TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildButton(
                  label: isIdle ? 'Lap' : (isRunning ? 'Lap' : 'Reset'),
                  icon: isIdle ? Icons.flag_outlined : (isRunning ? Icons.flag_outlined : Icons.refresh),
                  onTap: isIdle ? null : (isRunning ? _lap : _reset),
                  color: Colors.white24,
                  textColor: isIdle ? Colors.white24 : Colors.white,
                ),
                const SizedBox(width: 20),
                _buildButton(
                  label: isRunning ? 'Stop' : 'Start',
                  icon: isRunning ? Icons.pause : Icons.play_arrow,
                  onTap: isRunning ? _stop : _start,
                  color: isRunning ? const Color(0xFFE65100) : const Color(0xFF00695C),
                  textColor: Colors.white,
                  large: true,
                ),
                const SizedBox(width: 20),
                _buildButton(
                  label: 'Hold',
                  icon: Icons.pause_circle_outline,
                  onTap: isRunning ? _stop : null,
                  color: isRunning ? Colors.white24 : Colors.white12,
                  textColor: isRunning ? Colors.white : Colors.white24,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          if (_laps.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Text('Laps', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(
                    '${_laps.length} recorded',
                    style: const TextStyle(color: Colors.white30, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(color: Colors.white10, height: 1),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: _laps.length,
                itemBuilder: (context, i) {
                  final lap = _laps[i];
                  final isBest = _laps.length > 1 && lap.split == _bestLap;
                  final isWorst = _laps.length > 1 && lap.split == _worstLap;

                  Color splitColor = Colors.white70;
                  if (isBest) splitColor = Colors.greenAccent;
                  if (isWorst) splitColor = Colors.orangeAccent;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 52,
                          child: Text(
                            'Lap ${lap.index}',
                            style: const TextStyle(color: Colors.white38, fontSize: 13),
                          ),
                        ),
                        if (isBest)
                          const _Tag(label: 'Best', color: Colors.greenAccent)
                        else if (isWorst)
                          const _Tag(label: 'Worst', color: Colors.orangeAccent)
                        else
                          const SizedBox(width: 40),
                        const Spacer(),
                        Text(
                          _format(lap.split),
                          style: TextStyle(
                            color: splitColor,
                            fontSize: 15,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 90,
                          child: Text(
                            _format(lap.time),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Colors.white30,
                              fontSize: 13,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required VoidCallback? onTap,
    required Color color,
    required Color textColor,
    bool large = false,
  }) {
    final size = large ? 80.0 : 64.0;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: textColor, size: large ? 32 : 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
