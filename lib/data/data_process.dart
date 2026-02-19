import 'dart:io';

class DataProcess {
  /// Проверка статуса Zabbix Agent на удаленном сервере
  Future<String> checkZabbixAgentStatus(
    String serverHost,
    String username,
    String osType,
  ) async {
    try {
      final os = osType.toLowerCase();

      if (os.contains('windows')) {
        final result = await Process.run('powershell.exe', [
          '-Command',
          'Get-Service -ComputerName "$serverHost" -Name "Zabbix Agent" -ErrorAction Stop | Format-Table Status, Name, DisplayName -AutoSize',
        ]);

        if (result.exitCode != 0) {
          return 'Ошибка при проверке статуса на Windows сервере $serverHost: ${result.stderr}';
        }

        return result.stdout.toString();
      }
      return 'Неподдерживаемый тип ОС';
    } catch (e) {
      return 'Ошибка при проверке статуса: $e';
    }
  }

  /// Остановка и удаление установленного Zabbix Agent
  ///
  /// Параметры:
  /// - [serverHost] - адрес/имя сервера
  /// - [username] - имя пользователя для SSH подключения
  /// - [osType] - тип ОС: 'linux', 'windows' или 'windows 2003'
  Future<String> removeZabbixAgent({
    required String serverHost,
    required String username,
    required String osType,
  }) async {
    try {
      final os = osType.toLowerCase();
      // if (os == 'linux') {
      //  return await _removeZabbixAgentLinux(serverHost, username);
      // } else
      if (os == 'windows' || os == 'windows 2003') {
        return await _removeZabbixAgentWindows(serverHost);
      }
      return 'Ошибка: Неподдерживаемый тип ОС. Используйте "linux", "windows" или "windows 2003"';
    } catch (e) {
      return 'Ошибка при удалении Zabbix Agent: $e';
    }
  }

  Future<String> _removeZabbixAgentWindows(String serverHost) async {
    try {
      final psScript =
          '''
# Проверка и повышение прав администратора
\$isAdmin = [Security.Principal.WindowsIdentity]::GetCurrent().Owner.IsWellKnown([Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid)
if (-not \$isAdmin) {
    Write-Host "Требуются права администратора. Переосведение..."
    \$scriptPath = \$MyInvocation.MyCommand.Path
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File ``"\$scriptPath``"" -Wait
    exit
}

 \$installPath = "C:\\'Program Files'\\'Zabbix Agent'"

try {
    # Остановка сервиса
    invoke-Command -ComputerName $serverHost -ScriptBlock {
      Stop-Service -Name "Zabbix Agent" -ErrorAction SilentlyContinue -Force
    }
    

    # Удаление сервиса
    invoke-Command -ComputerName $serverHost -ScriptBlock {
      if (Get-Service -Name "Zabbix Agent" -ErrorAction SilentlyContinue) {
        sc.exe delete "Zabbix Agent" | Out-Null
      }
    }

    # Попытка удаления через MSI (если установлен)
    \$product = Get-WmiObject -Class Win32_Product -ComputerName $serverHost | Where-Object { \$_.Name -like "Zabbix Agent*" }
    if (\$product) {
        \$product.Uninstall() | Out-Null
    }

    # Очистка файлов
    #if (Test-Path \$serverHost\$installPath) {
    #    Remove-Item -Path \$serverHost\$installPath -Recurse -Force -ErrorAction SilentlyContinue
    #}

    Write-Host "Zabbix Agent остановлен и удален"
}
catch {
    Write-Host "Ошибка: \$_"
    exit 1
}
''';

      final scriptFile = File(
        'C:\\Projects\\WindowsConsole\\zabbix_remove.ps1',
      );
      await scriptFile.writeAsString(psScript);

      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-File',
        scriptFile.path,
      ]);

      await scriptFile.delete();

      if (result.exitCode == 0) {
        return 'Zabbix Agent остановлен и удален на Windows сервере $serverHost\n${result.stdout}';
      }
      return 'Ошибка удаления на Windows: ${result.stderr}';
    } catch (e) {
      return 'Ошибка при удалении на Windows сервере: $e';
    }
  }

  String changeDNSName(String content, String datas) {
    if (content.contains("***")) {
      return content.replaceAll("***", datas);
    }
    return content;
  }
}
