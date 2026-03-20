import 'dart:io';
import 'package:process_run/process_run.dart';

class CommandsProcess {
  String _normalizeRemoteHost(String remoteHost) {
    final host = remoteHost.trim().replaceFirst(RegExp(r'^\\+'), '');
    return '\\\\$host';
  }

  String _normalizeInstallerPath(String installDistribPath) {
    final path = installDistribPath.trim();

    if (path.startsWith('\\\\') || RegExp(r'^[A-Za-z]:\\').hasMatch(path)) {
      return path;
    }

    return '\\\\$path';
  }

  /// Запуск Zabbix Agent на удалённом ПК
  Future<String> startZabbixAgent(String remoteHost) async {
    try {
      final result = await Process.run('psexec.exe', [
        '$remoteHost net start "Zabbix Agent',
      ]);
      return result.stdout.toString();
    } catch (e) {
      return "Ошибка при запуске агента на Windows сервере $remoteHost : $e";
    }
  }

  Future<void> installZabbixAgentOnRemotePC(
    String remoteHost,
    String zabbixServerAddress,
    String zabbixDnsAddress,
    String installDistribPath,
  ) async {
    try {
      final remoteTarget = _normalizeRemoteHost(remoteHost);
      final installerPath = _normalizeInstallerPath(installDistribPath);

      final result = await Process.run('psexec.exe', [
        '/s',
        remoteTarget,
        'msiexec.exe',
        '/i',
        installerPath,
        '/qn',
        '/norestart',
        'SERVER=$zabbixServerAddress',
        'HOSTNAME=$zabbixDnsAddress',
      ], runInShell: true);

      //final shell = Shell();

      if (result.exitCode == 0) {
        print('Zabbix Agent успешно установлен на $remoteHost');
      } else {
        final details = 'stderr: ${result.stderr}\nstdout: ${result.stdout}'
            .trim();
        final hint = result.stderr.toString().contains('1619')
            ? '\nПодсказка: код 1619 означает, что MSI недоступен на удалённом ПК. '
                  'Используйте путь, доступный удалённой машине (например, \\\\server\\share\\agent.msi) '
                  'или запуск PsExec с ключом -c для копирования MSI.'
            : '';
        print(
          'Ошибка при установке Zabbix Agent на $remoteHost: $details$hint',
        );
      }
    } catch (e) {
      print('Исключение при установке Zabbix Agent на $remoteHost: $e');
    }
  }

  Future<String> installZabbixAgentOnRemotePCWithShell(
    String remoteHost,
    String zabbixServerAddress,
    String zabbixDnsAddress,
    String installDistribPath,
  ) async {
    try {
      final shell = Shell();

      final result = await shell.run(
        '''psexec.exe /s \\\\$remoteHost msiexec.exe /I $installDistribPath /qn /norestart SERVER=$zabbixServerAddress HOSTNAME=$zabbixDnsAddress''',
      );

      // if (result.exitCode == 0) {
      //   return 'Zabbix Agent успешно установлен на $remoteHost';
      // }

      return 'Ошибка при установке Zabbix Agent на $remoteHost: $result';
    } catch (e) {
      return 'Исключение при установке Zabbix Agent на $remoteHost: $e';
    }
  }

  Future<String> installZabbixAgentOnRemotePCWithProcessRun(
    String remoteHost,
    String zabbixServerAddress,
    String zabbixDnsAddress,
    String installDistribPath,
  ) async {
    try {
      final remoteTarget = _normalizeRemoteHost(remoteHost);
      final installerPath = _normalizeInstallerPath(installDistribPath);

      final result = await runExecutableArguments('psexec.exe', [
        '/s',
        remoteTarget,
        'msiexec',
        '/i',
        installerPath,
        '/qn',
        '/norestart',
        'SERVER=$zabbixServerAddress',
        'HOSTNAME=$zabbixDnsAddress',
      ]);

      if (result.exitCode == 0) {
        return 'Zabbix Agent успешно установлен на $remoteHost';
      }

      return 'Ошибка при установке Zabbix Agent на $remoteHost: ${result.stderr}';
    } catch (e) {
      return 'Исключение при установке Zabbix Agent на $remoteHost: $e';
    }
  }

  Future<String> checkZabbixAgentStatus(String remoteHost) async {
    try {
      final result = await Process.run('powershell.exe', [
        '-Command',
        'Get-Service -ComputerName $remoteHost -Name "Zabbix Agent" | Select-Object -Property Status',
      ]);
      if (result.exitCode == 0) {
        return result.stdout.toString().trim();
      } else {
        print(
          'Ошибка при проверке статуса Zabbix Agent на $remoteHost: ${result.stderr}',
        );
        return 'Ошибка';
      }
    } catch (e) {
      print('Исключение при проверке статуса Zabbix Agent на $remoteHost: $e');
      return 'Исключение';
    }
  }

  Future<void> uninstallZabbixAgentOnRemotePC(String remoteHost) async {
    try {
      final result = await Process.run('powershell.exe', [
        'Invoke-Command -ComputerName $remoteHost -ScriptBlock {Stop-Service "Zabbix Agent" -Force -ErrorAction SilentlyContinue sc.exe delete "Zabbix Agent"}',
      ]);
    } catch (e) {
      print('Исключение при удалении Zabbix Agent на $remoteHost: $e');
    }
  }
}
