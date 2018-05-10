using RollsMary.SysRetryProcess.DataContext;
using System;
using System.Configuration;

namespace RollsMary.SysRetryProcess.Helper {
    public class SysRetryProcessUtil {
        public static string GetAppConfigValue(string pName) {
            string _rtn = string.Empty;
            try {
                if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                    _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
                }
            } catch { }
            return _rtn;
        }
        private static string __RollsMaryConnectionString = string.Empty;
        public static string RollsMaryConnectionString {
            get {
                if (string.IsNullOrEmpty(__RollsMaryConnectionString)) {
                    try {
                        string pName = "RollsMary.SysRetryProcess.Properties.Settings.RollsMaryConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __RollsMaryConnectionString;
            }
        }

        private static string __RollsMaryOperateConnectionString = string.Empty;
        public static string RollsMaryOperateConnectionString {
            get {
                if (string.IsNullOrEmpty(__RollsMaryOperateConnectionString)) {
                    try {
                        string pName = "RollsMary.SysRetryProcess.Properties.Settings.RollsMary_OperateConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __RollsMaryOperateConnectionString;
            }
        }

        private static string __SysRetryProcessConnectionString = string.Empty;
        public static string SysRetryProcessConnectionString {
            get {
                if (string.IsNullOrEmpty(__SysRetryProcessConnectionString)) {
                    try {
                        string pName = "RollsMary.SysRetryProcess.Properties.Settings.SysRetryProcessConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __SysRetryProcessConnectionString;
            }
        }

        public static int? GetAppConfigIntValue(string pName) {
            string _value = GetAppConfigValue(pName);
            int _result = 0;
            if (int.TryParse(_value, out _result)) {
                return _result;
            }
            return null;
        }

        public static bool GetAppConfigBoolValue(string pName) {
            string _value = GetAppConfigValue(pName);
            if (_value != null && _value.ToUpper() == "true") {
                return true;
            }
            return false;
        }

        private static string __MachineName = string.Empty;
        public static string MachineName {
            get {
                if (string.IsNullOrEmpty(__MachineName)) {
                    __MachineName = System.Environment.MachineName;
                }
                return __MachineName;
            }
        }

        private static int __UpdateSysRetryProcessOrder = 0;

        public static int UpdateSysRetryProcessOrder {
            get { return __UpdateSysRetryProcessOrder; }
            set { __UpdateSysRetryProcessOrder = value; }
        }

        /// <summary>
        /// svc有Error時，Send Email信息給admin
        /// </summary>
        /// <param name="pExc"></param>
        public static void SendLogToEmail(Exception pExc, string pRemark = "") {

        }

        public static bool IsOnlyOpenOneTask(string pType) {
            return false;
        }

        public static string GetStringMaxLength(string pString, int pMaxLength = -1) {
            if (pString == null) {
                return pString;
            }
            int _length = pString.Length;
            pString = pString.Replace("\r\n", "");
            if (pMaxLength <= 0 || pMaxLength >= _length) {
                return pString;
            }
            return pString.Substring(0, pMaxLength) + "...";
        }

        static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public static void WriteLog(string pData) {

            try {
                _Log.Trace(pData);
            } catch (Exception _ex) {
            }
            // System.Threading.Thread.Sleep(100);

        }

        public static void ConsoleLog(string pMsg) {
            try {
                Console.WriteLine(string.Format("{0} {1}", pMsg, DateTime.Now.ToShortTimeString()));
            } catch (Exception _ex) {

            }
        }

        public static void DebugLog(Exception pEx) {
            try {
                Console.WriteLine(pEx.Message);
            } catch (Exception _ex) {

            }
        }

        public static void DebugLog(GetSysRetryProcessResult pObj) {
            try {
                if (pObj.wResponse != null || pObj.wFailCnt > 0) {
                    Console.WriteLine(string.Format("SysRetryProcess Item:{0}, wTranNo={1}, wFailCnt={2} ,Last wResponse={3}",
                        pObj.wProcessName, pObj.wTranNo, pObj.wFailCnt, GetStringMaxLength(pObj.wResponse, 100)));
                } else {
                    Console.WriteLine(string.Format("SysRetryProcess Item:{0}, wTranNo={1}",
                      pObj.wProcessName, pObj.wTranNo));
                }

            } catch (Exception _ex) {

            }
        }
    }
}
