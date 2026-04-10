class ApiEndpoints {
  static const systemInfo = '/api/v2.0/system/info';
  static const systemVersion = '/api/v2.0/system/version';
  static const reporting = '/api/v2.0/reporting/get_data';
  static const systemReboot = '/api/v2.0/system/reboot';
  static const systemShutdown = '/api/v2.0/system/shutdown';
  static const pools = '/api/v2.0/pool';
  static const datasets = '/api/v2.0/pool/dataset';
  static const shares = '/api/v2.0/sharing/smb';
  static const networkInterfaces = '/api/v2.0/interface';

  static const apps = '/api/v2.0/app';
  static const appStart = '/api/v2.0/app/start';
  static const appStop = '/api/v2.0/app/stop';

  static const listDir = '/api/v2.0/filesystem/listdir';
  static const download = '/api/v2.0/filesystem/get';
  static const upload = '/api/v2.0/filesystem/put';
}
