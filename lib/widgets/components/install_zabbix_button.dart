import 'package:flutter/material.dart';
import 'package:flutter_windows_console/data/commands_process.dart';

class InstallZabbixButton extends StatelessWidget {
  final TextEditingController remoteHostController;
  final TextEditingController zabbixServerAddressController;
  final TextEditingController zabbixDnsAddressController;
  final String installDistribPath;

  const InstallZabbixButton({
    super.key,
    required this.remoteHostController,
    required this.zabbixServerAddressController,
    required this.zabbixDnsAddressController,
    required this.installDistribPath,
  });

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
              title: Text('Установка Zabbix Agent'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Выполняется установка, пожалуйста подождите...'),
                  ],
                ),
              ),
            );
          },
        );

        try {
          final result = await comProcess
              .installZabbixAgentOnRemotePCWithProcessRun(
                remoteHostController.text,
                zabbixServerAddressController.text,
                zabbixDnsAddressController.text,
                installDistribPath.isNotEmpty
                    ? installDistribPath
                    : 'uomz-bkup2\\ITNEWS\\Zabbix\\zabbix_agent-7.4.6-windows-amd64-openssl.msi',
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
                title: Text('Ошибка установки'),
                content: Text('Не удалось завершить установку: $e'),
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
      child: Text('Установить Zabbix Agent'),
    );
  }
}
