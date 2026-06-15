import 'package:flutter/material.dart';

import '../engines/stt_engine_manager.dart';

class EngineSelector extends StatelessWidget {
  final SttEngineManager engineManager;

  const EngineSelector({super.key, required this.engineManager});

  @override
  Widget build(BuildContext context) {
    final engines = engineManager.engines;
    final currentId = engineManager.currentEngineId;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('转写引擎', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentId,
                isDense: true,
                dropdownColor: Color(0xFF1a1a2e),
                style: TextStyle(fontSize: 11, color: Colors.grey),
                items: engines.map((e) => DropdownMenuItem(
                  value: e.id,
                  child: Text(e.name, overflow: TextOverflow.ellipsis),
                )).toList(),
                onChanged: (id) {
                  if (id != null) engineManager.setCurrentEngine(id);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
