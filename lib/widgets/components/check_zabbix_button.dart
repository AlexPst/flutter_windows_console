import 'package:flutter/material.dart';
import 'package:flutter_windows_console/data/commands_process.dart';

class CheckZabbixButton extends StatelessWidget {
  final TextEditingController nameServerController;

  const CheckZabbixButton({super.key, required this.nameServerController});

  @override
  Widget build(BuildContext context) {
    final comProcess = CommandsProcess();
    return ElevatedButton(
      onPressed: () async {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Проверка статуса Zabbix Agent'),
              content: SizedBox(
                width: 500,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Подключение к серверу...'),
                  ],
                ),
              ),
            );
          },
        );

        try {
          final result = await comProcess.checkZabbixAgentStatus(
            nameServerController.text,
          );

          Navigator.of(context).pop();

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Результат проверки Zabbix Agent'),
                content: Text(result),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('OK'),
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
                title: Text('Ошибка при проверке Zabbix Agent'),
                content: Text(e.toString()),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('OK'),
                  ),
                ],
              );
            },
          );
        }
      },
      child: Text('Проверить статус Zabbix Agent'),
    );
  }
}
