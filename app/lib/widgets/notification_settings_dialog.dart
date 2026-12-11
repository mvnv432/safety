import 'package:flutter/material.dart';

import '../state/health_alert_controller.dart';

class NotificationSettingsDialog extends StatefulWidget {
  final AlertMode currentMode;

  const NotificationSettingsDialog({super.key, required this.currentMode});

  @override
  State<NotificationSettingsDialog> createState() =>
      _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState
    extends State<NotificationSettingsDialog> {
  late AlertMode _selectedMode;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.currentMode;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Notification settings'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose which health alerts trigger '
                'system notifications.',
                style: TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 16),

              RadioGroup<AlertMode>(
                groupValue: _selectedMode,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _selectedMode = value;
                  });
                },
                child: const Column(
                  children: [
                    RadioListTile<AlertMode>(
                      value: AlertMode.all,
                      title: Text('All health alerts'),
                      subtitle: Text('All monitored health parameters.'),
                      contentPadding: EdgeInsets.zero,
                    ),

                    RadioListTile<AlertMode>(
                      value: AlertMode.eventsOnly,
                      title: Text('Event-based alerts only'),
                      subtitle: Text(
                        'Blood pressure, blood oxygen '
                        'and temperature.',
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),

                    RadioListTile<AlertMode>(
                      value: AlertMode.disabled,
                      title: Text('Disabled'),
                      subtitle: Text('Monitor without notifications.'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Notification preferences do not affect '
                'runner health assessments.',
                style: TextStyle(color: Colors.white38, fontSize: 12),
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
        FilledButton(
          onPressed: () {
            Navigator.pop(context, _selectedMode);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
