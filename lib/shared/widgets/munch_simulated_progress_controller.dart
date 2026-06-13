import 'dart:async';

/// Eases toward ~92% while work is in flight; call [complete] when done.
class MunchSimulatedProgressController {
  void Function(double progress)? onChanged;

  double progress = 0;
  Timer? _timer;
  bool _completed = false;

  void start() {
    _completed = false;
    progress = 0;
    onChanged?.call(progress);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_completed) return;
      if (progress >= 0.92) return;
      final delta = (0.92 - progress) * 0.045 + 0.003;
      progress = (progress + delta).clamp(0, 0.92);
      onChanged?.call(progress);
    });
  }

  Future<void> complete() async {
    _completed = true;
    _timer?.cancel();
    progress = 1;
    onChanged?.call(progress);
    await Future<void>.delayed(const Duration(milliseconds: 280));
  }

  void dispose() {
    _timer?.cancel();
  }
}
