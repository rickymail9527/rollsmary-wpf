using System;

namespace RollsMary.Share.Helper {
    public class CoreMonitorUtil {
        public static string GetWcfPointAddress() {
            try {
                string pName = "EndPointAddress";
                string _rtn = string.Empty;
                if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                    _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
                }
                return _rtn;
            }
            catch (Exception _ex) {
                return string.Empty;
            }
        }
        private static string __MonitorPipeName;
        public static string MonitorPipeName {
            get {
                if (string.IsNullOrEmpty(__MonitorPipeName)) {
                    __MonitorPipeName = "monitor" + GetWcfKey();
                }
                return __MonitorPipeName;
            }

        }
        private static string __RollsmaryPipName;
        public static string RollsmaryPipName {
            get {
                if (string.IsNullOrEmpty(__RollsmaryPipName)) {
                    __RollsmaryPipName = "rollsmary" + GetWcfKey();
                }
                return __RollsmaryPipName;
            }
        }

        private static string __wcfKey = string.Empty;
        public static string GetWcfKey() {
            string _wcfName = GetWcfPointAddress();
            try {
                _wcfName = _wcfName ?? "";
                _wcfName = _wcfName.Replace("/", "_").Replace(":", "").Replace(".", "").ToLower();
                __wcfKey = _wcfName;
            }
            catch (Exception _ex) {
                __wcfKey = _wcfName;
            }
            return __wcfKey;
        }

    }
}
