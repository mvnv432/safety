import 'package:flutter/material.dart';

class ServerSettingsDialog extends StatefulWidget {
  final String currentUrl;
  final String defaultUrl;

  const ServerSettingsDialog({
    super.key,
    required this.currentUrl,
    required this.defaultUrl,
  });

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  late final TextEditingController _controller;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.currentUrl);
  }

  void _save() {
    final url = _controller.text.trim();
    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'ws' && uri.scheme != 'wss') ||
        uri.host.isEmpty ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.userInfo.isNotEmpty) {
      setState(() {
        _errorMessage = 'Enter a valid WebSocket server address.';
      });
      return;
    }

    final normalizedUrl = url.endsWith('/')
        ? url.substring(0, url.length - 1)
        : url;

    Navigator.pop(context, normalizedUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Server settings'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Configure the address of the marathon '
                'data generator.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.url,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  labelText: 'WebSocket server',
                  hintText: 'ws://10.0.2.2:8080',
                  errorText: _errorMessage,
                  errorMaxLines: 2,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Android Studio emulator:\n'
                'ws://10.0.2.2:8080\n\n'
                'Physical Android device:\n'
                'ws://<host-ip>:8080',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  setState(() {
                    _controller.text = widget.defaultUrl;
                    _errorMessage = null;
                  });
                },
                child: const Text('Restore default'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
