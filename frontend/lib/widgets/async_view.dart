import 'package:courseriver/services/api_client.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/widgets/message_view.dart';
import 'package:flutter/material.dart';

/// Loads data and shows a spinner, an error with a retry button, or the result.
///
/// Loads again when [reloadOn] changes, keeping the old result on screen meanwhile.
/// [builder] must return a scrollable, so that pulling down refreshes it.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({required this.load, required this.builder, this.reloadOn, super.key});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final Object? reloadOn;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  (T,)? _result;
  String? _error;
  int _latestLoad = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(AsyncView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadOn != widget.reloadOn) _load();
  }

  Future<void> _load() async {
    final load = ++_latestLoad;
    try {
      final data = await widget.load();
      if (!mounted || load != _latestLoad) return;
      setState(() {
        _result = (data,);
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted || load != _latestLoad) return;
      if (_result != null) showMessage(context, error.message, isError: true);
      setState(() => _error = error.message);
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (result != null) {
      return RefreshIndicator(onRefresh: _load, child: widget.builder(context, result.$1));
    }
    final error = _error;
    if (error == null) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: 'Loading'));
    }
    return MessageView(
      icon: Icons.cloud_off,
      message: error,
      action: OutlinedButton(onPressed: _retry, child: const Text('Try again')),
    );
  }
}
