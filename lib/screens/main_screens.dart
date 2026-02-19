import 'package:flutter/material.dart';
import 'package:flutter_windows_console/data/data_process.dart';

import 'package:flutter_windows_console/widgets/install_zabbix_agent_widget.dart';

class MainScreens extends StatefulWidget {
  const MainScreens({super.key});

  @override
  State<MainScreens> createState() => _MainScreensState();
}

class _MainScreensState extends State<MainScreens>
    with SingleTickerProviderStateMixin {
  //final TextEditingController _controller = TextEditingController();
  //final TextEditingController _osVersionController = TextEditingController();
  DataProcess dataProcess = DataProcess();
  //final String _statusResult = 'Результат будет отображен здесь';
  //final bool _isLoading = false;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Zabbix Agent Manager'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.install_desktop), text: 'Установка агента'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [InstallZabbixAgentWidget()],
      ),
    );
  }
}
