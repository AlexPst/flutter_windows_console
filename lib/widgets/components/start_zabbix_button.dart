import 'package:flutter/material.dart';
import 'package:flutter_windows_console/data/commands_process.dart';

class StartZabbixButton extends StatelessWidget {
  final TextEditingController remoteHostController;

  const StartZabbixButton({super.key, required this.remoteHostController});

  @override
  Widget build(BuildContext context) {
    final CommandsProcess comProcess = CommandsProcess();
    return ElevatedButton(
      onPressed: () async {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Запуск Zabbix Agent'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Выполняется запуск, пожалуйста подождите...'),
                  ],
                ),
              ),
            );
          },
        );

        try {
          final result = await comProcess.startZabbixAgent(
            remoteHostController.text,
          );

          Navigator.of(context).pop();

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Результат установки'),
                content: Text(result),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Закрыть'),
                  ),
                ],
              );
            },
          );
        } catch (e) {
          Navigator.of(context).pop();

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Ошибка запуска'),
                content: Text('Не удалось запустить: $e'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Закрыть'),
                  ),
                ],
              );
            },
          );
        }
      },
      child: Text('Запустить Zabbix Agent'),
    );
  }
}
