class ApiConfig {
  // 根据测试环境选择合适的API地址

  // 选项1：Android模拟器 (推荐用于模拟器测试)
  static const String emulatorUrl = 'http://10.0.2.2:3000/api';

  // 选项2：iOS模拟器
  static const String iosSimulatorUrl = 'http://localhost:3000/api';

  // 选项3：真机测试 (需要将localhost替换为你的电脑IP)
  // 查找你的电脑IP地址：
  // - Windows: 在终端运行 ipconfig，查找IPv4地址
  // - Mac/Linux: 在终端运行 ifconfig 或 ip addr
  // 示例：如果你的电脑IP是 192.168.1.100，那么地址就是 http://192.168.1.100:3000/api
  static const String deviceUrl = 'http://192.168.1.100:3000/api'; // 请修改为你的实际IP

  // 选项4：生产环境
  static const String productionUrl = 'https://your-api-domain.com/api';

  // 当前使用的API地址 - 根据你的测试环境修改这里
  static String get baseUrl {
    // 自动检测平台（可选）
    // return emulatorUrl; // 模拟器测试时取消注释
    // return deviceUrl;   // 真机测试时取消注释并修改IP地址
    return emulatorUrl; // 默认使用模拟器地址
  }

  // 临时调试方法：运行时获取电脑IP地址
  static String getDeviceUrl(String ipAddress) {
    return 'http://$ipAddress:3000/api';
  }

  // 获取本机IP地址的说明
  static const String ipInstructions = '''
要获取你电脑的IP地址：

Windows:
1. 打开命令提示符(CMD)
2. 输入: ipconfig
3. 找到"IPv4地址"，例如: 192.168.1.100

Mac/Linux:
1. 打开终端
2. 输入: ifconfig 或 ip addr show
3. 找到inet地址，例如: 192.168.1.100

然后在真机测试时，将deviceUrl中的IP地址替换为你找到的IP地址。
确保手机和电脑连接在同一个WiFi网络下。
''';
}
