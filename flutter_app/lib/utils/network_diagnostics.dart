import 'dart:io';
import 'package:flutter/foundation.dart';

class NetworkDiagnostics {
  /// 检查网络连接
  static Future<bool> checkConnection(String host, int port) async {
    try {
      final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 5));
      socket.destroy();
      return true;
    } catch (e) {
      debugPrint('连接检查失败: $e');
      return false;
    }
  }

  /// 获取本地IP地址
  static Future<String?> getLocalIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list(includeLinkLocal: false, includeLoopback: false);

      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.any) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('获取IP地址失败: $e');
    }
    return null;
  }

  /// 运行完整的诊断
  static Future<Map<String, dynamic>> runDiagnostics() async {
    final results = <String, dynamic>{};

    // 检查常见端口
    final hosts = [
      {'host': 'localhost', 'port': 3000, 'name': '本地开发服务器'},
      {'host': '10.0.2.2', 'port': 3000, 'name': 'Android模拟器'},
      {'host': '192.168.1.1', 'port': 3000, 'name': '本地网络 (192.168.1.1)'},
    ];

    final connectionResults = <String, bool>{};

    for (var hostInfo in hosts) {
      final host = hostInfo['host'] as String;
      final port = hostInfo['port'] as int;
      final name = hostInfo['name'] as String;

      final isConnected = await checkConnection(host, port);
      connectionResults[name] = isConnected;

      if (isConnected) {
        results['可用的API服务器'] = name;
      }
    }

    results['连接测试'] = connectionResults;

    // 获取本地IP
    final localIp = await getLocalIpAddress();
    if (localIp != null) {
      results['本机IP地址'] = localIp;
    }

    return results;
  }

  /// 生成诊断报告
  static String generateDiagnosticsReport(Map<String, dynamic> results) {
    final buffer = StringBuffer();

    buffer.writeln('=== 网络诊断报告 ===\n');

    if (results.containsKey('本机IP地址')) {
      buffer.writeln('✓ 本机IP地址: ${results['本机IP地址']}');
    }

    if (results.containsKey('可用的API服务器')) {
      buffer.writeln('✓ 可用的API服务器: ${results['可用的API服务器']}');
    } else {
      buffer.writeln('✗ 未找到可用的API服务器');
    }

    buffer.writeln('\n连接测试结果:');

    if (results.containsKey('连接测试')) {
      final connectionResults = results['连接测试'] as Map<String, bool>;
      connectionResults.forEach((name, isConnected) {
        final status = isConnected ? '✓' : '✗';
        buffer.writeln('$status $name: ${isConnected ? "连接成功" : "连接失败"}');
      });
    }

    return buffer.toString();
  }
}
