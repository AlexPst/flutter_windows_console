import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_windows_console/data/commands_process.dart';
import 'package:flutter_windows_console/data/data_process.dart';
import 'package:flutter_windows_console/widgets/components/check_zabbix_button.dart';
import 'package:flutter_windows_console/widgets/components/install_zabbix_button.dart';
import 'package:flutter_windows_console/widgets/components/start_zabbix_button.dart';
import 'package:flutter_windows_console/widgets/components/uinstall_zabbix_button.dart';

class InstallZabbixAgentWidget extends StatefulWidget {
  const InstallZabbixAgentWidget({super.key});

  @override
  State<InstallZabbixAgentWidget> createState() =>
      _InstallZabbixAgentWidgetState();
}

class _InstallZabbixAgentWidgetState extends State<InstallZabbixAgentWidget> {
  final TextEditingController _nameServerForAgent = TextEditingController();
  final TextEditingController _serverHostController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _dnsNameZabbixServerController =
      TextEditingController();
  final TextEditingController _agentPortController = TextEditingController();
  final TextEditingController _osVersionController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _zabbixDistDirectory;
  DataProcess dataProcess = DataProcess();
  CommandsProcess comProcess = CommandsProcess();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text('This is the Install Zabbix Agent Widget'),
            TextField(
              controller: _nameServerForAgent,
              decoration: InputDecoration(hintText: 'Доменное имя сервера'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _serverHostController,
              decoration: InputDecoration(hintText: 'Адрес Zabbix сервера'),
            ),

            SizedBox(height: 16),
            TextField(
              controller: _dnsNameZabbixServerController,
              decoration: InputDecoration(hintText: 'DNS имя Zabbix сервера'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _agentPortController,
              decoration: InputDecoration(hintText: 'Порт агента'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _osVersionController,
              decoration: InputDecoration(hintText: 'Версия ОС'),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(hintText: 'Имя пользователя'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _passwordController,
                    decoration: InputDecoration(hintText: 'Пароль'),
                    obscureText: true,
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _zabbixDistDirectory == null
                        ? 'Дистрибутив не выбран'
                        : 'Дистрибутив: $_zabbixDistDirectory',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final directoryPath = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['msi'],
                    );
                    if (directoryPath != null && mounted) {
                      setState(() {
                        _zabbixDistDirectory = directoryPath.files.single.path;
                      });
                    }
                  },
                  child: Text('Выбрать папку'),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CheckZabbixButton(
                    nameServerController: _nameServerForAgent,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: StartZabbixButton(
                    remoteHostController: _nameServerForAgent,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: InstallZabbixButton(
                    remoteHostController: _nameServerForAgent,
                    zabbixServerAddressController: _serverHostController,
                    zabbixDnsAddressController: _dnsNameZabbixServerController,
                    installDistribPath: _zabbixDistDirectory ?? '',
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: UninstallZabbixButton(
                    remoteHostController: _nameServerForAgent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
