import 'package:flutter/material.dart';
import '../theme/renew_style.dart';

class VoiceAssistantWidget extends StatelessWidget {
  final bool listening;
  final String lastCommand;
  final Function(String) onCommand;

  const VoiceAssistantWidget({
    super.key,
    required this.onCommand,
    this.listening = false,
    this.lastCommand = "",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            listening ? Icons.mic : Icons.mic_none,
            color: listening ? Colors.green : Colors.blue,
            size: 28,
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listening ? "Listening..." : "Ready for voice command",
                  style: RenewStyle.label.copyWith(fontSize: 14),
                ),
                if (lastCommand.isNotEmpty)
                  Text(
                    "Heard: $lastCommand",
                    style: RenewStyle.label.copyWith(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
              ],
            ),
          ),

          // Optional debug mic trigger
          IconButton(
            icon: const Icon(Icons.record_voice_over),
            onPressed: () => onCommand("start race"), // test
          ),
        ],
      ),
    );
  }
}
