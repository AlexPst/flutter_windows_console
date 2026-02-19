import 'package:flutter/material.dart';
import 'package:flutter_windows_console/data/data_process.dart';

class UninstallZabbixButton extends StatelessWidget {
  final TextEditingController remoteHostController;

  const UninstallZabbixButton({super.key, required this.remoteHostController});

  @override
  Widget build(BuildContext context) {
    final dataProcess = DataProcess();
    return ElevatedButton(
      onPressed: () async {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Удаление Zabbix Agent'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Выполняется удаление, пожалуйста подождите...'),
                  ],
                ),
              ),
            );
          },
        );

        try {
          final result = await dataProcess.removeZabbixAgent(
            serverHost: remoteHostController.text,
            username: '', // Укажите имя пользователя, если требуется
            osType: 'windows', // Укажите тип ОС, если требуется
          );

          Navigator.of(context).pop();

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Результат удаления Zabbix Agent'),
                content: Text(result),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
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
                title: Text('Ошибка удаления Zabbix Agent'),
                content: Text('Не удалось завершить удаление: $e'),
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
      child: Text('Удалить Zabbix Agent'),
    );
  }
}
